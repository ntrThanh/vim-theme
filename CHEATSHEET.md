# 📖 CẨM NANG TRA CỨU PHÍM TẮT VIM / NEOVIM (CHEATSHEET TOÀN TẬP)

> **Quy ước:**
> - Phím **`<leader>`** trong cấu hình của bạn là phím **Cách** (<kbd>Space</kbd>).
> - Để thực hiện các lệnh gõ phím, hãy chắc chắn bạn đang ở **Normal Mode** (nhấn <kbd>Esc</kbd> trước khi bấm).

---

## 1. Các chế độ & Thoát an toàn (Survival Guide)

| Thao tác | Phím bấm | Mô tả |
| :--- | :--- | :--- |
| **Về Normal Mode** | <kbd>Esc</kbd> hoặc <kbd>Ctrl</kbd>+<kbd>[</kbd> | Đưa con trỏ về chế độ lệnh an toàn |
| **Chuyển sang gõ chữ** | <kbd>i</kbd> (Insert trước con trỏ) / <kbd>a</kbd> (Append sau con trỏ) | Bắt đầu nhập văn bản |
| **Thêm dòng mới** | <kbd>o</kbd> (mở dòng phía dưới) / <kbd>O</kbd> (mở dòng phía trên) | Tạo dòng mới và chuyển sang Insert Mode |
| **Lưu file** | `:w` + <kbd>Enter</kbd> | Lưu file hiện tại (Write) |
| **Lưu rồi thoát** | `:wq` + <kbd>Enter</kbd> hoặc <kbd>ZZ</kbd> | Lưu file và thoát Vim |
| **Thoát không lưu** | `:q!` + <kbd>Enter</kbd> hoặc <kbd>ZQ</kbd> | Bỏ qua mọi thay đổi và thoát |
| **Đóng tất cả cửa sổ** | `:qa!` + <kbd>Enter</kbd> (không lưu) / `:wqa` (lưu tất cả) | Thoát toàn bộ buffer/tab/cửa sổ đang mở |

---

## 2. Di chuyển con trỏ siêu tốc (Navigation)

### Di chuyển cơ bản
* <kbd>h</kbd> (Trái) • <kbd>j</kbd> (Xuống) • <kbd>k</kbd> (Lên) • <kbd>l</kbd> (Phải)

### Di chuyển theo Từ & Dòng
* <kbd>w</kbd> : Nhảy đến **đầu từ tiếp theo** (*Word*).
* <kbd>b</kbd> : Nhảy lùi về **đầu từ phía trước** (*Back*).
* <kbd>e</kbd> : Nhảy đến **cuối từ hiện tại** (*End*).
* <kbd>0</kbd> (số không) : Nhảy về **đầu dòng**.
* <kbd>^</kbd> : Nhảy về **ký tự đầu tiên có chữ** (bỏ qua khoảng trắng thụt lề).
* <kbd>$</kbd> : Nhảy về **cuối dòng**.

### Di chuyển toàn văn bản
* <kbd>g</kbd><kbd>g</kbd> : Nhảy lên **dòng đầu tiên** của file.
* <kbd>G</kbd> : Nhảy xuống **dòng cuối cùng** của file.
* `<số>G` hoặc `:<số>` + <kbd>Enter</kbd> : Nhảy đến dòng cụ thể (Ví dụ `45G` đến dòng 45).
* <kbd>Ctrl</kbd> + <kbd>d</kbd> : Cuộn màn hình **xuống nửa trang** (*Down*).
* <kbd>Ctrl</kbd> + <kbd>u</kbd> : Cuộn màn hình **lên nửa trang** (*Up*).
* <kbd>%</kbd> : Nhảy qua lại giữa cặp dấu ngoặc đóng/mở tương ứng `()`, `{}`, `[]`.

---

## 3. Chỉnh sửa code & Text Objects ("Ma thuật" cho Coder)

### Thao tác đơn
* <kbd>u</kbd> : **Undo** (Hoàn tác).
* <kbd>Ctrl</kbd> + <kbd>r</kbd> : **Redo** (Khôi phục lại thao tác vừa undo).
* <kbd>x</kbd> : Xóa 1 ký tự dưới con trỏ (tương đương phím Delete).
* <kbd>r</kbd> + `<ký tự>` : Thay thế đúng ký tự dưới con trỏ thành ký tự mới (Replace).
* <kbd>d</kbd><kbd>d</kbd> : **Cắt (xóa)** nguyên dòng hiện tại.
* <kbd>y</kbd><kbd>y</kbd> : **Copy** nguyên dòng hiện tại (*Yank*).
* <kbd>p</kbd> : **Dán (Paste)** xuống phía dưới dòng hiện tại.
* <kbd>P</kbd> (Shift + p) : Dán lên phía trên dòng hiện tại.
* <kbd>></kbd><kbd>></kbd> / <kbd><</kbd><kbd><</kbd> : Thụt dòng vào trong / lùi dòng ra ngoài.

### Text Objects (Cực kỳ mạnh mẽ)
Công thức: **[Hành động: `c` (thay thế), `d` (xóa), `y` (copy)]** + **[`i` (inside - bên trong) hoặc `a` (around - cả ngoặc)]** + **[Đối tượng]**

| Lệnh | Ý nghĩa |
| :--- | :--- |
| `ci"` | Xóa nội dung **bên trong dấu ngoặc kép `""`** và cho phép gõ từ mới ngay lập tức |
| `ca"` | Xóa **cả nội dung lẫn cặp ngoặc kép `""`** |
| `ci(` hoặc `cib` | Đổi nội dung bên trong dấu ngoặc đơn `()` |
| `ci{` hoặc `ciB` | Đổi nội dung bên trong dấu ngoặc nhọn `{}` |
| `cit` | Đổi nội dung bên trong thẻ HTML/XML tag (ví dụ: `<div>...</div>`) |
| `diw` | Xóa từ hiện tại (*Delete Inside Word*) |
| `yiw` | Copy nhanh từ hiện tại mà không cần bôi đen |

---

## 4. Visual Mode & Sửa nhiều dòng cùng lúc (Multi-cursor)

* <kbd>v</kbd> : Bôi đen theo ký tự bình thường.
* <kbd>V</kbd> (Shift + v) : Bôi đen **nguyên cả dòng**.
* <kbd>Ctrl</kbd> + <kbd>v</kbd> : **Visual Block (Bôi đen dạng khối chữ nhật)**.

> 💡 **Mẹo sửa nhiều dòng cùng lúc:**
> 1. Đặt con trỏ ở đầu dòng đầu tiên cần sửa.
> 2. Bấm <kbd>Ctrl</kbd> + <kbd>v</kbd>.
> 3. Bấm phím <kbd>j</kbd> để kéo khối chữ nhật xuống các dòng dưới.
> 4. Bấm <kbd>Shift</kbd> + <kbd>i</kbd> (<kbd>I</kbd>) rồi gõ đoạn text muốn chèn (ví dụ `// ` để comment).
> 5. Bấm <kbd>Esc</kbd> ➔ **Tất cả các dòng sẽ tự động được chèn đồng loạt!**

---

## 5. Tìm kiếm & Thay thế

* `/<từ_khóa>` + <kbd>Enter</kbd> : Tìm kiếm xuôi xuống dưới.
* `?<từ_khóa>` + <kbd>Enter</kbd> : Tìm kiếm ngược lên trên.
* <kbd>n</kbd> : Nhảy đến kết quả tiếp theo.
* <kbd>N</kbd> : Nhảy về kết quả trước đó.
* `*` : Đặt con trỏ vào 1 từ và bấm `*` để tự động tìm tất cả các từ giống vậy trong file.
* `:%s/cũ/mới/g` + <kbd>Enter</kbd> : Thay thế tất cả chữ "cũ" thành "mới" trong toàn bộ file.
* `:%s/cũ/mới/gc` + <kbd>Enter</kbd> : Thay thế có hỏi xác nhận từng vị trí (`y` là đồng ý, `n` là bỏ qua).

---

## 6. Chia màn hình & Cửa sổ (Splits)

| Phím bấm | Chức năng |
| :--- | :--- |
| `:vsplit` (hoặc `:vsp`) | Chia đôi màn hình theo **chiều dọc** (mở 2 file song song) |
| `:split` (hoặc `:sp`) | Chia đôi màn hình theo **chiều ngang** |
| <kbd>Ctrl</kbd> + <kbd>w</kbd> sau đó bấm <kbd>h</kbd>/<kbd>j</kbd>/<kbd>k</kbd>/<kbd>l</kbd> | **Chuyển con trỏ** qua lại giữa các cửa sổ chia đôi |
| <kbd>Ctrl</kbd> + <kbd>w</kbd> sau đó bấm <kbd>c</kbd> | Đóng cửa sổ chia đôi hiện tại |
| <kbd>Ctrl</kbd> + <kbd>w</kbd> sau đó bấm <kbd>=</kbd> | Cân bằng kích thước các cửa sổ đều nhau |

---

## 7. Phím tắt cấu hình riêng của bạn (Tokyo Night + NvChad)

### 🌳 Cây thư mục (NvimTree)
* <kbd>Space</kbd> + <kbd>e</kbd> hoặc <kbd>F2</kbd> : **Bật / Tắt cây thư mục bên trái**
* <kbd>a</kbd> : Tạo file mới (thêm `/` để tạo folder mới)
* <kbd>r</kbd> : Đổi tên file (Rename)
* <kbd>d</kbd> : Xóa file (Delete)
* <kbd>Enter</kbd> : Mở file

### 💻 Terminal tích hợp
* <kbd>Space</kbd> + <kbd>t</kbd> + <kbd>t</kbd> hoặc <kbd>F4</kbd> : **Bật / Tắt Terminal nổi (Floating popup)**
* <kbd>Space</kbd> + <kbd>h</kbd> : Mở terminal chia ngang phía dưới
* <kbd>Space</kbd> + <kbd>v</kbd> : Mở terminal chia dọc bên phải
* Gõ `exit` : Đóng hoàn toàn terminal

### 🔍 Tìm kiếm siêu tốc (Telescope)
* <kbd>Space</kbd> + <kbd>f</kbd> + <kbd>f</kbd> : Tìm file theo tên
* <kbd>Space</kbd> + <kbd>f</kbd> + <kbd>w</kbd> : Tìm kiếm chữ trong cả dự án (**Live Grep**)
* <kbd>Space</kbd> + <kbd>f</kbd> + <kbd>o</kbd> : Xem các file mở gần đây
* <kbd>Space</kbd> + <kbd>f</kbd> + <kbd>b</kbd> : Tìm trong danh sách các tab đang mở

### 📑 Quản lý Tab & Giao diện
* <kbd>Tab</kbd> / <kbd>Shift</kbd> + <kbd>Tab</kbd> : Chuyển sang tab file bên phải / bên trái
* <kbd>Space</kbd> + <kbd>x</kbd> : Đóng tab hiện tại
* <kbd>Space</kbd> + <kbd>/</kbd> : Bật / tắt comment dòng code
* <kbd>Space</kbd> + <kbd>t</kbd> + <kbd>h</kbd> : **Đổi theme trực tiếp** (Live Preview)
* <kbd>Space</kbd> + <kbd>c</kbd> + <kbd>h</kbd> : Mở bảng tra cứu phím tắt tích hợp trong Neovim
