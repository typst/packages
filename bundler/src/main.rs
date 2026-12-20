mod author;
mod categories;
mod disciplines;
mod model;
mod timestamp;

use std::env::args;
use std::fs;
use std::io;
use std::path::Path;
use std::path::PathBuf;
use std::sync::LazyLock;

use anyhow::{Context, bail};
use image::codecs::webp::{WebPEncoder, WebPQuality};
use image::imageops::FilterType;
use semver::Version;
use spdx::LicenseId;
use typst_syntax::VirtualPath;
use typst_syntax::package::{PackageInfo, PackageManifest, UnknownFields};
use unicode_ident::{is_xid_continue, is_xid_start};

use self::author::validate_author;
use self::categories::validate_category;
use self::disciplines::validate_discipline;
use self::model::*;
use self::timestamp::determine_timestamps;

const DIST: &str = "dist";
const THUMBS_DIR: &str = "thumbnails";
const READMES_DIR: &str = "readmes";

struct Config {
    out_dir: PathBuf,
    skip_license_validation: bool,
}

enum Msg<T> {
    Data(T),
    Done,
}

fn main() -> anyhow::Result<()> {
    println!("Starting bundling.");

    let mut next_is_out = false;

    let config = Config {
        out_dir: args()
            .skip(1)
            .find(|arg| {
                if next_is_out {
                    return true;
                }
                next_is_out = arg == "--out-dir" || arg == "-o";
                false
            })
            .unwrap_or_else(|| DIST.to_string())
            .into(),
        skip_license_validation: args().skip(1).any(|arg| arg == "--skip-license-validation"),
    };

    let mut namespace_errors = vec![];

    for entry in walkdir::WalkDir::new("packages")
        .min_depth(1)
        .max_depth(1)
        .sort_by_file_name()
    {
        let entry = entry.context("cannot read entries in directory \"packages\".\nHint: does the current working directory contain a directory \"packages\"?")?;
        if !entry
            .metadata()
            .context("cannot read metadata for entries in directory \"packages\"")?
            .is_dir()
        {
            continue;
        }

        let path = entry.into_path();
        let namespace = path
            .file_name()
            .context("cannot read namespace folder name")?
            .to_str()
            .context("invalid namespace")?;

        println!("Processing namespace: {}", namespace);
        let namespace_dir = config.out_dir.join(namespace);

        let mut paths = vec![];
        let mut index = vec![];
        let mut package_errors = vec![];
        fs::create_dir_all(namespace_dir.join(THUMBS_DIR))
            .context("could not create output directory")?;
        fs::create_dir_all(namespace_dir.join(READMES_DIR))
            .context("could not create directory for READMEs")?;

        let (thumb_sender, thumb_receiver) = std::sync::mpsc::channel();
        // The scope blocks until all thumbnails have been processed.
        rayon::scope(|scope| {
            for entry in walkdir::WalkDir::new(&path).min_depth(2).max_depth(2) {
                let entry = entry.with_context(|| {
                    format!(
                        "could not read item in namespace directory \"packages/{}\"",
                        namespace
                    )
                })?;

                if !entry
                    .metadata()
                    .with_context(|| {
                        format!(
                        "could not read metadata for item in namespace directory \"packages/{}\"",
                        namespace
                    )
                    })?
                    .is_dir()
                {
                    bail!(
                        "{}: a package directory may only contain version sub-directories, not files.",
                        entry.path().display()
                    );
                }

                let path = entry.into_path();

                if path
                    .file_name()
                    .and_then(|name| name.to_str())
                    .and_then(|name| Version::parse(name).ok())
                    .is_none()
                {
                    bail!(
                        "{}: Directory is not a valid version number",
                        path.display()
                    );
                }

                let res = process_package(
                    &config,
                    scope,
                    &thumb_sender,
                    &path,
                    &namespace_dir,
                    namespace,
                );
                match res {
                    Ok(info) => {
                        paths.push(path);
                        index.push(info);
                    }
                    Err(err) => package_errors.push(
                        err.context(format!("failed to process package at {}", path.display())),
                    ),
                }
            }

            Ok(())
        })?;

        // Send the done message and wait for thumbnail processing to complete.
        thumb_sender.send(Msg::Done).unwrap();
        while let Ok(msg) = thumb_receiver.recv() {
            match msg {
                Msg::Data(Ok(())) => (),
                Msg::Data(Err(err)) => package_errors.push(err),
                Msg::Done => break,
            }
        }

        println!("Determining timestamps.");
        determine_timestamps(&paths, &mut index)
            .context("failed to determine package creation timestamps")?;

        // Sort the index.
        index.sort_by_key(|info| (info.package.name.clone(), info.package.version));

        println!("Writing index.");

        // This index is allowed to be used by third parties: Both the Typst CLI
        // and the web app download this index. However, we give no stability
        // guarantees.
        fs::write(
            namespace_dir.join("index.json"),
            serde_json::to_vec(&index.iter().map(IndexPackageInfo::from).collect::<Vec<_>>())
                .context("serialization of compact package index failed")?,
        )?;

        // The index.extra.json is an implementation detail of typst.app. This
        // file should not be used by third parties: They should instead use
        // index.json.
        fs::write(
            namespace_dir.join("index.extra.json"),
            serde_json::to_vec(
                &index
                    .iter()
                    .map(ExtraIndexPackageInfo::from)
                    .collect::<Vec<_>>(),
            )
            .context("serialization of extra package index failed")?,
        )?;

        println!("Writing READMEs.");

        let readme_dir = namespace_dir.join(READMES_DIR);

        // The README files are an implementation detail of typst.app. They
        // should not be used by third parties.
        for item in &index {
            let path =
                readme_dir.join(format!("{}-{}.md", item.package.name, item.package.version));
            fs::write(path, &item.readme)?;
        }

        if !package_errors.is_empty() {
            namespace_errors.push((namespace.to_string(), package_errors));
        }
    }

    println!("Done.");

    if !namespace_errors.is_empty() {
        eprintln!("Failed to process some packages:");
        for (namespace, errors) in namespace_errors {
            eprintln!("  Namespace: {}", namespace);
            for error in errors {
                eprintln!("    {:#}", error);
            }
        }

        eprintln!("Failing packages omitted from index.");
        std::process::exit(1);
    }

    Ok(())
}

/// Create an archive for a package.
fn process_package(
    config: &Config,
    scope: &rayon::Scope,
    thumb_sender: &std::sync::mpsc::Sender<Msg<anyhow::Result<()>>>,
    path: &Path,
    namespace_dir: &Path,
    namespace: &str,
) -> anyhow::Result<FullIndexPackageInfo> {
    println!("Bundling {}.", path.display());

    validate_no_symlinks(path)?;

    let manifest =
        parse_manifest(config, path, namespace).context("failed to parse package manifest")?;
    let buf = build_archive(path, &manifest).context("failed to build archive")?;
    let readme = read_readme(path)?;

    validate_archive(&buf).context("failed to validate archive")?;
    write_archive(&manifest.package, &buf, namespace_dir).context("failed to write archive")?;

    if let Some(template) = &manifest.template {
        let Some(thumbnail) = &template.thumbnail else {
            bail!("thumbnails are required for templates");
        };
        let original_path = parse_relative_path(thumbnail.as_str())
            .context("thumbnail path")?
            .realize(path)
            .context("thumbnail path")?;
        let thumb_dir = namespace_dir.join(THUMBS_DIR);
        let filename = format!("{}-{}", manifest.package.name, manifest.package.version);
        let thumb_sender = thumb_sender.clone();

        // Offload thumbnail processing to the rayon thread pool, since it takes
        // the majority of CPU time.
        scope.spawn(move |_| {
            let res = process_thumbnail(&original_path, &thumb_dir, filename).with_context(|| {
                format!("failed to process thumbnail at {}", original_path.display())
            });
            thumb_sender.send(Msg::Data(res)).unwrap();
        });
    }

    Ok(FullIndexPackageInfo {
        package: manifest.package,
        template: manifest.template,
        readme,
        size: buf.len(),
        // These will be filled in later.
        updated_at: 0,
        released_at: 0,
    })
}

/// Ensure that the package contains no symlinks.
fn validate_no_symlinks(dir_path: &Path) -> anyhow::Result<()> {
    for entry in walkdir::WalkDir::new(dir_path) {
        let entry = entry?;
        if entry.path_is_symlink() {
            bail!("symlinks are not allowed (at {})", entry.path().display());
        }
    }
    Ok(())
}

fn validate_no_unknown_fields(
    unknown_fields: &UnknownFields,
    key: Option<&str>,
) -> anyhow::Result<()> {
    if !unknown_fields.is_empty() {
        match key {
            Some(key) => bail!(
                "unknown fields in `{key}`: {:?}",
                unknown_fields.keys().collect::<Vec<_>>()
            ),
            None => bail!(
                "unknown fields: {:?}",
                unknown_fields.keys().collect::<Vec<_>>()
            ),
        }
    }

    Ok(())
}

/// Read and validate the package's manifest.
fn parse_manifest(
    config: &Config,
    path: &Path,
    namespace: &str,
) -> anyhow::Result<PackageManifest> {
    let src = fs::read_to_string(path.join("typst.toml"))?;

    let manifest: PackageManifest = toml::from_str(&src)?;
    let expected = format!(
        "packages/{namespace}/{}/{}",
        manifest.package.name, manifest.package.version
    );

    validate_no_unknown_fields(&manifest.unknown_fields, None)?;
    validate_no_unknown_fields(&manifest.package.unknown_fields, Some("package"))?;

    if path != Path::new(&expected) {
        bail!("package directory name and manifest are mismatched");
    }

    if !is_ident(&manifest.package.name) {
        bail!("package name is not a valid identifier");
    }

    for author in &manifest.package.authors {
        validate_author(author).context("error while checking author name")?;
    }

    if manifest.package.description.is_none() {
        bail!("package description is missing");
    }

    if manifest.package.categories.len() > 3 {
        bail!("package can have at most 3 categories");
    }

    for category in &manifest.package.categories {
        validate_category(category)?;
    }

    for discipline in &manifest.package.disciplines {
        validate_discipline(discipline)?;
    }

    if !config.skip_license_validation {
        let Some(license) = &manifest.package.license else {
            bail!("package license is missing");
        };

        let license =
            spdx::Expression::parse(license).context("failed to parse SPDX license expression")?;

        for requirement in license.requirements() {
            let id = requirement
                .req
                .license
                .id()
                .context("license must not contain a referencer")?;

            if !id.is_osi_approved() && !is_allowed_cc(id) {
                bail!(
                    "license is neither OSI approved nor an allowed CC license: {}",
                    id.full_name
                );
            }
        }
    }

    // We prefer relative paths, but two packages already have absolute paths,
    // so there's an exception for these.
    let virtual_entrypoint = match manifest.package.name.as_str() {
        "shuxuejuan" | "pardioid" => {
            VirtualPath::new(&manifest.package.entrypoint).map_err(Into::into)
        }
        _ => parse_relative_path(&manifest.package.entrypoint),
    }
    .context("package entrypoint")?;
    let real_entrypoint = virtual_entrypoint
        .realize(path)
        .context("package entrypoint")?;

    validate_typst_file(&real_entrypoint, "package entrypoint")?;

    if let Some(template) = &manifest.template {
        validate_no_unknown_fields(&template.unknown_fields, Some("template"))?;

        if manifest.package.categories.is_empty() {
            bail!("template packages must have at least one category");
        }

        let virtual_path = parse_relative_path(&template.path).context("template path")?;
        let real_path = virtual_path.realize(path).context("template path")?;

        let virtual_entrypoint =
            parse_relative_path(&template.entrypoint).context("template entrypoint")?;
        let real_entrypoint = virtual_entrypoint
            .realize(&real_path)
            .context("template entrypoint")?;

        validate_typst_file(&real_entrypoint, "template entrypoint")?;
    }

    Ok(manifest)
}

/// Ensure that paths used in manifests are relative (as opposed to absolute).
///
/// Absolute paths are not needed in the context of manifests, so we don't
/// want them on Universe.
fn parse_relative_path(path: &str) -> anyhow::Result<VirtualPath> {
    let virtualized = VirtualPath::new(path)?;
    if path.starts_with('/') {
        // Backslashes are already disallowed by `VirtualPath` and Windows drive
        // letters require a colon which is rejected below.
        bail!("path must not start with `/`");
    }
    if path.contains(':') {
        // Windows drive letters.
        bail!("path must not contain `:`");
    }
    Ok(virtualized)
}

/// Return the README file as a string.
fn read_readme(dir_path: &Path) -> anyhow::Result<String> {
    fs::read_to_string(dir_path.join("README.md")).context("failed to read README.md")
}

/// Build a compressed archive for a directory.
fn build_archive(dir_path: &Path, manifest: &PackageManifest) -> anyhow::Result<Vec<u8>> {
    let mut buf = vec![];
    let compressed = flate2::write::GzEncoder::new(&mut buf, flate2::Compression::default());
    let mut builder = tar::Builder::new(compressed);
    builder.mode(tar::HeaderMode::Deterministic);

    let mut overrides = ignore::overrides::OverrideBuilder::new(dir_path);
    for exclusion in &manifest.package.exclude {
        if exclusion.starts_with('!') {
            bail!("globs with '!' are not supported");
        }
        let exclusion = exclusion.trim_start_matches("./");
        overrides.add(&format!("!{exclusion}"))?;
    }

    // Always ignore the thumbnail. Anchor the path at the package root so a
    // bare filename does not also match the same name in subdirectories.
    if let Some(template) = &manifest.template
        && let Some(thumbnail) = &template.thumbnail
    {
        let thumbnail = parse_relative_path(thumbnail.as_str()).context("thumbnail path")?;
        overrides.add(&format!("!{}", thumbnail.get_with_slash()))?;
    }

    for entry in ignore::WalkBuilder::new(dir_path)
        .overrides(overrides.build()?)
        .sort_by_file_name(|a, b| a.cmp(b))
        // Disable non-local ignore features
        .parents(false)
        .require_git(false)
        .git_global(false)
        .git_exclude(false)
        // Keep local ignore features for now.
        .git_ignore(true)
        .ignore(true)
        .hidden(true)
        .build()
    {
        let entry = entry?;
        let file_path = entry.path();
        let mut local_path = file_path.strip_prefix(dir_path)?;
        if local_path.as_os_str().is_empty() {
            local_path = Path::new(".");
        }
        println!("  Adding {}", local_path.display());
        if let Some(name) = local_path.file_name() {
            let name = name.to_str().context("file name is invalid UTF-8")?;
            if is_windows_reserved(name) {
                bail!("file name `{name}` is reserved on Windows and disallowed");
            }
            if name.ends_with(['.', ' ']) {
                // Windows strips trailing dots and spaces.
                bail!("file name `{name}` must not end with a dot or space");
            }
        }
        builder.append_path_with_name(file_path, local_path)?;
    }

    builder.finish()?;
    drop(builder);
    Ok(buf)
}

/// Ensures that the archive can be decompressed and read.
fn validate_archive(buf: &[u8]) -> anyhow::Result<()> {
    let decompressed = flate2::read::GzDecoder::new(io::Cursor::new(&buf));
    let mut tar = tar::Archive::new(decompressed);
    for entry in tar.entries()? {
        let _ = entry?;
    }
    Ok(())
}

/// Write a compressed archive to the output directory.
fn write_archive(info: &PackageInfo, buf: &[u8], namespace_dir: &Path) -> anyhow::Result<()> {
    let path = namespace_dir.join(format!("{}-{}.tar.gz", info.name, info.version));
    fs::write(path, buf)?;
    Ok(())
}

/// Process the thumbnail image for a package and write it to the `dist`
/// directory in large and small version.
fn process_thumbnail(
    original_path: &Path,
    thumb_dir: &Path,
    filename: String,
) -> anyhow::Result<()> {
    let hopefully_max_encoded_size = 1024 * 1024;

    let extension = original_path
        .extension()
        .context("thumbnail has no extension")?
        .to_ascii_lowercase();

    if extension != "png" && extension != "webp" {
        bail!("thumbnail must be a PNG or WebP image");
    }

    // Get file size.
    let file_size = fs::metadata(original_path)?.len() as usize;
    if file_size > 3 * 1024 * 1024 {
        bail!("thumbnail must be smaller than 3 MiB");
    }

    let mut image = image::open(original_path)?;

    // Ensure that the image has at least a certain minimum size.
    let longest_edge = image.width().max(image.height());
    if longest_edge < 1080 {
        bail!("each thumbnail's longest edge must be at least 1080 px long");
    }

    // We produce a full-size and a miniature thumbnail.
    let thumbnail_path = thumb_dir.join(format!("{filename}.webp"));
    let miniature_path = thumb_dir.join(format!("{filename}-small.webp"));

    // Choose a fast filter for the miniature.
    let miniature = image.resize(400, 400, FilterType::CatmullRom);
    let miniature_buf = encode_webp(&miniature, 85)?;
    fs::write(miniature_path, miniature_buf)?;

    // Thumbnails that are WebP already and in the budget should be copied as-is.
    if extension == "webp" && file_size < hopefully_max_encoded_size {
        fs::copy(original_path, thumbnail_path)?;
        return Ok(());
    }

    // Try to encode as WebP without resizing. If that fits into the budget,
    // we're done.
    let mut quality = 98;
    let buf = encode_webp(&image, quality)?;
    if buf.len() < hopefully_max_encoded_size {
        fs::write(&thumbnail_path, buf)?;
    }

    // We're still too big. Fix it.
    if longest_edge <= 1920 {
        // Resizing doesn't help. Reduce quality instead.
        quality = 70;
    } else {
        image = image.resize(1920, 1920, FilterType::Lanczos3);
    }

    let buf = encode_webp(&image, quality)?;
    fs::write(&thumbnail_path, buf)?;

    Ok(())
}

/// Encodes a lossy WebP.
fn encode_webp(image: &image::DynamicImage, quality: u8) -> anyhow::Result<Vec<u8>> {
    // A big fight is going on in the Image crate's GitHub: They want to
    // remove the C dependency for WebP encoding but the Rust alternative
    // does not support lossy encoding. Many people are unhappy about this.
    let mut buf = Vec::new();
    #[allow(deprecated)]
    WebPEncoder::new_with_quality(&mut buf, WebPQuality::lossy(quality)).encode(
        image.to_rgb8().as_raw(),
        image.width(),
        image.height(),
        image::ColorType::Rgb8,
    )?;
    Ok(buf)
}

/// Check that a Typst file exists, its name ends in `.typ`, and that it is valid
/// UTF-8.
fn validate_typst_file(path: &Path, name: &str) -> anyhow::Result<()> {
    if !path.exists() {
        bail!("{name} is missing");
    }

    if path.extension().is_none_or(|ext| ext != "typ") {
        bail!("{name} must have a .typ extension");
    }

    fs::read_to_string(path).context("failed to read {name} file")?;
    Ok(())
}

/// Whether a string is a valid Typst identifier.
fn is_ident(string: &str) -> bool {
    let mut chars = string.chars();
    chars
        .next()
        .is_some_and(|c| is_id_start(c) && chars.all(is_id_continue))
}

/// Whether a character can start an identifier.
fn is_id_start(c: char) -> bool {
    is_xid_start(c) || c == '_'
}

/// Whether a character can continue an identifier.
fn is_id_continue(c: char) -> bool {
    is_xid_continue(c) || c == '_' || c == '-'
}

// Check that a license is any version of CC-BY, CC-BY-SA, or CC0.
fn is_allowed_cc(license: LicenseId) -> bool {
    static RE: LazyLock<regex::Regex> =
        LazyLock::new(|| regex::Regex::new(r"^CC(-BY|-BY-SA|0)-[0-9]\.[0-9](-[A-Z]+)?$").unwrap());

    RE.is_match(license.name)
}

/// Whether the given file name is reserved on Windows.
///
/// Copied from <https://github.com/typst/typst/blob/ddaaa2eeb1857fb1ad72b9122e0c57ba8e293e3f/crates/typst-syntax/src/path.rs#L499-L522>.
fn is_windows_reserved(name: &str) -> bool {
    #[rustfmt::skip]
    fn is_reserved_base(basename: &str) -> bool {
        matches!(
            basename,
            "CON" | "PRN" | "AUX" | "NUL"
                | "COM0" | "COM1" | "COM2" | "COM3" | "COM4" | "COM5" | "COM6"
                | "COM7" | "COM8" | "COM9" | "COM¹" | "COM²" | "COM³"
                | "LPT0" | "LPT1" | "LPT2" | "LPT3" | "LPT4" | "LPT5" | "LPT6"
                | "LPT7" | "LPT8" | "LPT9" | "LPT¹" | "LPT²" | "LPT³"
                | "CONIN$" | "CONOUT$"
        )
    }

    // Some Windows versions also allow arbitrary characters after a dot or
    // colon in device names (and trailing spaces before that suffix).
    let base = name
        .split(['.', ':'])
        .next()
        .unwrap_or(name)
        .trim_end_matches(' ');
    base.len() <= 7 && is_reserved_base(&base.to_ascii_uppercase())
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::atomic::{AtomicU64, Ordering};

    static TEMP_COUNTER: AtomicU64 = AtomicU64::new(0);

    struct TempDir(PathBuf);

    impl TempDir {
        fn new() -> Self {
            let path = std::env::temp_dir().join(format!(
                "bundler-thumbnail-exclude-{}-{}",
                std::process::id(),
                TEMP_COUNTER.fetch_add(1, Ordering::Relaxed)
            ));
            fs::create_dir_all(&path).unwrap();
            Self(path)
        }
    }

    impl Drop for TempDir {
        fn drop(&mut self) {
            let _ = fs::remove_dir_all(&self.0);
        }
    }

    fn archive_paths(buf: &[u8]) -> Vec<String> {
        let decoder = flate2::read::GzDecoder::new(buf);
        let mut archive = tar::Archive::new(decoder);
        archive
            .entries()
            .unwrap()
            .map(|entry| {
                entry
                    .unwrap()
                    .path()
                    .unwrap()
                    .to_string_lossy()
                    .replace('\\', "/")
            })
            .collect()
    }

    #[test]
    fn thumbnail_exclude_is_anchored_to_package_root() {
        let dir = TempDir::new();
        fs::create_dir_all(dir.0.join("template")).unwrap();
        fs::write(dir.0.join("thumbnail.png"), b"root").unwrap();
        fs::write(dir.0.join("template/thumbnail.png"), b"nested").unwrap();
        fs::write(dir.0.join("lib.typ"), b"").unwrap();
        fs::write(dir.0.join("template/main.typ"), b"").unwrap();

        let manifest: PackageManifest = toml::from_str(
            r#"
            [package]
            name = "demo"
            version = "0.1.0"
            entrypoint = "lib.typ"

            [template]
            path = "template"
            entrypoint = "main.typ"
            thumbnail = "thumbnail.png"
            "#,
        )
        .unwrap();

        let paths = archive_paths(&build_archive(&dir.0, &manifest).unwrap());

        assert!(
            !paths.iter().any(|path| path == "thumbnail.png"),
            "root thumbnail should be excluded, got {paths:?}"
        );
        assert!(
            paths.iter().any(|path| path == "template/thumbnail.png"),
            "matching filename in a subdirectory should be kept, got {paths:?}"
        );
    }
}
