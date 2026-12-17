// ================================================================
// SANG-MATH 1.1.3 — bộ macro đề thi THPT, sách, BBT, hình học CeTZ, OMR và sang-typst.
// Entry point: #import "@preview/sang-math:1.1.3": *
// ================================================================

// ── Stable public API ────────────────────────────────────────────
#import "bbt.typ": *            // BBT, Bảng biến thiên, Bảng xét dấu
#import "sang-exam.typ": *      // Trắc nghiệm, Tự luận, q-wrap...
#import "exam-templates.typ": * // Preset giao diện đề thi đẹp
#import "book-templates.typ": * // Preset giao diện sách, SGK, chuyên đề (legacy)
#import "print-layouts.typ": *  // Layout 70/30, nháp đảo bên khi in hai mặt
#import "math-sym.typ": *       // Ký hiệu toán tắt (vô cùng, tập hợp...)
#import "geometry.typ": *       // Hình học phẳng/không gian CeTZ (legacy v1)
#import "omr-qr.typ": *         // Tự động tạo mã QR đáp án chấm thi OMR

// ── Core utilities ───────────────────────────────────────────────
#import "core/math-utils.typ": *  // linspace, lerp, rotate-2d, vec-*
#import "core/colors.typ": *      // sm-blue, sm-red, sm-green... (palette chuẩn)

// ── Geometry 2D ──────────────────────────────────────────────────
#import "geometry-2d/conics.typ": *  // draw-parabola, draw-ellipse, draw-hyperbola

// ── Geometry 3D ──────────────────────────────────────────────────
#import "geometry-3d/curves-3d.typ": *   // draw-helix, draw-spring, helix-points
#import "geometry-3d/revolution.typ": *  // draw-cylinder, draw-cone, draw-sphere

// ── Additional modules (v1.0.3) ──────────────────────────────────
#import "sang-book.typ" as book     // Chuyên đề, Sách (smartbox, theorem...)
#import "sang-beamer.typ" as beamer // Beamer presentation (slide, make-questions)

#import "omr.typ": sang-omr-sheet, sang-omr-catalog, sang-omr-code

// ── Kiểu chữ toán chuẩn LaTeX (1.1.1) — chỉ chạy khi bật #show: sang-typst ──
#import "typo.typ": sang-typst, sfrac, num, qty, tg, cotg, arctg, arccotg, cung, goc
