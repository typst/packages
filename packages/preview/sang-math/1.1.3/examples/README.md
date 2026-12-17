# Ví dụ mẫu sang-math 1.1.3

- [canonical-exam.typ](canonical-exam.typ): mẫu chuẩn một import cho đề thi, lời giải, bảng đáp án, QR và xuất JSON.
- [text-fig.typ](text-fig.typ): chữ ôm hình tự động trong câu hỏi và từng bước lời giải (`step(fig: ...)`).
- [exam-spacing.typ](exam-spacing.typ): kiểm tra khoảng cách câu hỏi và công thức phân số display.
- [qr-12-2-4.typ](qr-12-2-4.typ): đề 12 TN, 2 Đ/S, 4 TLN, QR đáp án và phiếu A5 ghép trong đề A4.
- [omr/new-state-example.typ](omr/new-state-example.typ): `state("sbd").update("1001")` ghi/tô bốn cột đầu, hai cột cuối để học sinh điền.
- [omr/12-2-4.typ](omr/12-2-4.typ): file include A5, không thay khổ trang của đề.
- [Thư viện 26 mẫu mới](../omr/README.md): danh sách ID, khổ giấy và file in riêng.
- [qr-12-4-6.typ](qr-12-4-6.typ), [omr/state-example.typ](omr/state-example.typ): cách dùng phiếu 12–4–6 cũ; SBD ngắn cũng là tiền tố ở các cột đầu.

Biên dịch từ checkout `typst/packages` bằng Typst 0.15.0 trở lên:

```bash
typst compile --root . --package-path packages packages/preview/sang-math/1.1.3/examples/qr-12-2-4.typ /tmp/qr-12-2-4.pdf
```
