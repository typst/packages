# Reproducible scientific documents from the start
It is encouraged to create scientific documents which are reproducible
on the long-term. In order to facilitate reproducibility in this UGent
template, Guix is used and the appropiate files are situated in this
directory.

If you don't care about long-term (bit-)reproducibility, just remove this
`.guix/` directory and disregard any mention of guix. An example about how
guix is used to enable reproducibility is found in [my dissertation][used-in].


## Getting Started
1. [Install GNU Guix][guix-install] (and do a `guix pull`). Guix is [FOSS][FOSS]
   software and intended for linux machines, but can also be used on Windows
   with [Windows Subsystem for Linux (WSL)][WSL].
2. Get the template on your PC (2 options, release version or latest git version):
   1. If you are ok with the Universe release of the template, you can actually
      start by following the normal steps to get a local copy! Reproducibility
      is still enabled since all needed guix files are part of the template.

      <details><summary>
      In fact, if Typst isn't yet installed, you can use guix 😎</summary>

      ```sh
      guix shell typst
      typst init @preview/sos-ugent-thesis # or other template name
      ```
      </details>
   2. Alternatively, to get the latest fixes with only `guix` installed, execute:
      ```sh
      guix time-machine --allow-untrusted-channels -C https://codeberg.org/th1j5/typst-sos-ugent-style/raw/branch/main/shared/template/.guix/channels-lock.scm -- \
      shell typst typst-sos-ugent-thesis.git -C -- \
      typst init @next/sos-ugent-thesis # or other template name
      ```
      This might take some time, since it will reproduce the exact environment
      on your PC.
3. Compile your document in a reproducible fashion. This will take some time,
   since guix reproduces the exact requested environment on your PC.
   ```sh
   cd <your main document folder>
   guix time-machine --allow-untrusted-channels -C .guix/channels-lock.scm -- \
   shell -m .guix/manifest.scm -C --preserve=^TERM$
   typst watch thesis.typ # or whatever main file
   ```
4. Make sure things remain reproducible and make this long command shorter by
   following the steps in ['Keeping things reproducible'](#keeping-things-reproducible).

<details id="cmd-explanation"><summary>
Explanation of every command and argument</summary>

* `guix` is the main command and has multiple subcommands, like `time-machine`,
  `shell` and `describe`. See `guix --help`.
* `guix time-machine` is used to run the following commands in the exact
  environment given by the `--channels` or `-C` argument. We add our
  `'sos-ugent-style` channel since it contains our packages. The command after
  the ` -- ` (remark the space!) is a normal `guix` subcommand, but executed
  within this environment[^1].
* `guix shell` loads some specified packages. Either we specify them like in
  step 2.2 of getting started, or with a manifest file (`--manifest` or `-m`)
  like in step 3.
  * A manifest is nicer of course, and if a file `manifest.scm` is available in
    the current directory, it is automatically used when using an empty
    `guix shell` (hence the tip later to make a symlink).
  * `-C` means `--container`. Important to check that `typst` doesn't just
    download packages from the internet, making it non-reproducible. It also
    ensures that programs from you environment cannot pollute the result.
    For example, if you have already another version of Typst installed, this
    will make sure the _correct_ version is used, specified according to the
    current channels.
  * `--preserve` ensures that this environment variable are passed to the
    container instead of set to a default value. This is needed for `TERM` to
    allow `typst watch` to correctly interact with our terminal. Just try it
    without and you'll see what I mean.
* `typst` is the command you get when installing Typst. Run `typst help` for
  more info. There are multiple ways to ensure you document has a deterministic
  timestamp: you can do so in [the document itself][req4repr] or by adding the
  `--creation-timestamp=1` argument or setting the `SOURCE_DATE_EPOCH`
  environment variable.
</details>


## Keeping things reproducible
### Requisites for reproducibility
In order to understand the practical tips better, you need to note that **two**
files are needed by guix for bit-reproducibility, answering two corresponding
questions:
* [`manifest.scm`]: **Which** software programs (or Typst packages) are needed to
  compute your end result? The specified packages are _the only ones available_
  when used inside a container! [Used by `guix shell`](#cmd-explanation).
* [`channels.scm`]: **How** to install these software programs and at which
  exact version. Channels are a kind of cookbook with recipes on how to prepare
  and install your requested programs. For example, the `'sos-ugent-style`
  channel [has the recipe][typst-sos-ugent-thesis.git] on how to prepare and
  install `typst-sos-ugent-thesis.git`.

  You can always use the latest edition of these cookbooks, but those recipes
  change a little over time. To keep the exact same recipes and thus package
  versions, you 'pin' or 'lock' the channel to a certain 'commit' (and call the
  file `channels-lock.scm` in this case). [This file is read by `guix pull` and
  `guix time-machine`](#cmd-explanation).

In short, with `guix time-machine` you buy the cookbooks and with `guix shell`
you pick & brew the recipes (programs).  
And I guess using these in a container to compile your document
deterministically is then eating a fancy meal🍰🤷?

It is not because all the software you use is reproducible, that the results
will be exactly the same, even when the input documents are. A simple example:
if you compile a Typst document without precaution now and 5 seconds later,
the pdf's will differ since they embed a different timestamp.
Hence this direct quote from the [Typst documentation][typstdate]:
> If you want to create byte-by-byte reproducible PDFs, set this to something other than `auto`.

That's why the sos-ugent-* templates contain the following line:
```typst
#set document(date: none) // or manually specified date
```
It should not matter at which time you compile it if the inputs are the same!!

Access to source code is another important requirement.
Learn more about [using guix for reproducible research][guix-repr-research].

### Practical tips
To make yourself comfortable.
* **Important**: store the current version you downloaded by searching for
  `EDIT` in the `channels-lock.scm` file. Follow the instructions to pin to
  the current commmit.
* Create a symlink `manifest.scm -> .guix/manifest.scm` in the root of your new
  Typst project with `ln -s .guix/manifest.scm manifest.scm`. Then you can use
  a plain `guix shell` instead of specifying the packages and/or the manifest.
* When importing a new Typst package, update your [`manifest.scm`] to include
  it too (read the comments on how to do this)
* Remove unneeded packages from the manifest. For easier distribution, all
  `sos-ugent` packages are specified in the manifest, both the release version
  ánd the git version, but this is not needed in your project.
* +-5 options to get rid of the long `guix time-machine` invocation:
  * Use something like `direnv` to automate this when in this project folder
    (TODO: expand on this option & ship by default -- see [documentation][buildtools])
  * Add the `'sos-ugent-style` channel to your [trusted channels][guix-pull] in
    `~/.config/guix/trusted-channels.scm`. You can then at least drop the
    `--allow-untrusted-channels`.
  * You can stash the environment in a profile kept locally on your PC. With
    `guix time-machine -C .guix/channels-lock.scm -- shell --root=tm` you
    create a symbolic link `tm`, which you can use every time you start
    working: `guix shell -p tm -C`.
  * (Execute `guix pull -C .guix/channels-lock.scm`. This will bring your
    complete `guix` command to these exact versions. If you use guix also for
    other usecases, _you probably don't want to do this_.)
  * Slightly better is to add `'sos-ugent-style` as a channel to `guix pull` and
    hence use the latest `typst` version combined with the latest `sos-ugent-*`
    version. When submitting, don't forget to fill in `channels-lock.scm` with
    the contents returned by `guix describe`.


> [!TIP]
> You don't need to always first fix guix before you can continue writing!
> Just use `guix time-machine -C .guix/channels-lock.scm -- shell`, i.e.
> without a container (`-C`). This way Typst can just download packages from
> the internet (non-reproducibly).
>
> Or even better:
> ```sh
> guix time-machine -C .guix/channels-lock.scm -- shell --root=tm
> guix shell -p tm
> ```
> Just run `typst compile thesis.typ` once in a while in a container to see if
> it still reproduces, certainly after importing a new package.

If you want to help make the Guix and Typst integration even better, check out
[the contribution page][contributing] and [some more info on our guix usage][guix-readme].


## Updating & switching between versions
If you are on a tagged release (like `v0.3.0`), use `typst-sos-ugent-thesis`
(or equivalent) in your manifest and `@preview/sos-ugent-style:1.0.0` in `.typ`
files. Besides the hassle-free font installation and free reproducibility
garanties, the experience should be exactly the same as from Typst Universe.
In fact, Universe releases are automatically build with guix.

If you're following the main branch or are pinned to a non-release commit, use
`typst-sos-ugent-thesis.git` in your manifest and `@preview/sos-ugent-style:1.0.0`
in `.typ` files. This is to signal to non-guix users that an unreleased version
is used.

To update to the latest SOS-UGent version, you just follow the instruction in
[`channels-lock.scm`](channels-lock.scm) to remove the pinned commit, update
and then re-pin for reproducibility.



[^1]: Or executed with the exact cookbook versions available as specified by
    `channels-lock.scm`. See the analogy in [Requisites for reproducibility][req4repr].

[req4repr]: #requisites-for-reproducibility
[used-in]: https://codeberg.org/th1j5/typst-sos-ugent-style#used-in
[guix-install]: https://guix.gnu.org/manual/1.5.0/en/html_node/Binary-Installation.html
[guix-pull]: https://guix.gnu.org/manual/devel/en/guix.html#Invoking-guix-pull-1
[guix-repr-research]: https://guix.gnu.org/cookbook/en/guix-cookbook.html#Reproducible-Research
[typst-sos-ugent-thesis.git]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/.guix/modules/ugent/packages/typst-sos-ugent.scm#L184
[contributing]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/docs/CONTRIBUTING.md
[guix-readme]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/.guix/README.md
[buildtools]: https://codeberg.org/th1j5/typst-sos-ugent-style/src/tag/v1.0.0/.guix/README.md#on-build-tools-and-command-runners
[`manifest.scm`]: ./manifest.scm
[`channels.scm`]: ./channels-lock.scm
[typstdate]: https://typst.app/docs/reference/model/document/#parameters-date

[FOSS]: https://en.wikipedia.org/wiki/Free_and_open-source_software
[WSL]: https://learn.microsoft.com/en-us/windows/wsl/install
