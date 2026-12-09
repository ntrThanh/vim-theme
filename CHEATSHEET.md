# 📖 CẨM NANG PHÍM TẮT NEOVIM (PHONG CÁCH VS CODE GỌN NHẸ)

> **Quy ước:**
> - Phím **`<leader>`** là phím **Cách** (<kbd>Space</kbd>). Quên phím nào chỉ cần bấm <kbd>Space</kbd> rồi chờ 0.4 giây, bảng gợi ý (**WhichKey**) sẽ tự hiện ra!
> - Khi mở dự án bằng `nvim` hoặc `nvim .` tại thư mục gốc, **cây thư mục bên trái sẽ tự động mở sẵn**.

---

## ⭐ 0. Top 10 phím tắt NHỚ NGAY TRONG 1 PHÚT (Giống VS Code)

| Việc cần làm | Phím dễ nhớ nhất | Phím thay thế | Mẹo nhớ |
| :--- | :--- | :--- | :--- |
| **Xem bảng phím tắt đầy đủ** | <kbd>Space</kbd>+<kbd>?</kbd> | <kbd>F1</kbd> | Mở bảng tra cứu nhanh giữa màn hình |
| **Bật / Tắt cây thư mục (trái)** | <kbd>Space</kbd>+<kbd>e</kbd> | <kbd>Ctrl</kbd>+<kbd>b</kbd> / <kbd>F2</kbd> | **E** = Explorer, `Ctrl+B` giống VS Code |
| **Bật / Ẩn Terminal (dưới)** | <kbd>Space</kbd>+<kbd>t</kbd> | <kbd>Ctrl</kbd>+<kbd>\\</kbd> / <kbd>Alt</kbd>+<kbd>j</kbd> / <kbd>F4</kbd> | **T** = Terminal (`Ctrl+\` dùng mọi chế độ) |
| **Tìm file nhanh** | <kbd>Space</kbd>+<kbd>f</kbd> | <kbd>Ctrl</kbd>+<kbd>p</kbd> | **F** = Find files |
| **Tìm chữ trong dự án** | <kbd>Space</kbd>+<kbd>g</kbd> | — | **G** = Grep text |
| **File mở gần đây** | <kbd>Space</kbd>+<kbd>o</kbd> | — | **O** = Old / Recent files |
| **Lưu file** | <kbd>Space</kbd>+<kbd>s</kbd> | <kbd>Ctrl</kbd>+<kbd>s</kbd> | **S** = Save (`Ctrl+S` dùng cả khi đang gõ) |
| **Hoàn tác (Undo)** | <kbd>Ctrl</kbd>+<kbd>z</kbd> | <kbd>u</kbd> | Giống VS Code |
| **Comment dòng / vùng chọn** | <kbd>Space</kbd>+<kbd>/</kbd> | <kbd>Ctrl</kbd>+<kbd>/</kbd> | Y hệt VS Code |
| **Chuyển tab (trên cùng)** | <kbd>Tab</kbd> / <kbd>Shift</kbd>+<kbd>Tab</kbd> | — | Qua tab kế / lùi tab trước |
| **Đóng tab hiện tại** | <kbd>Space</kbd>+<kbd>x</kbd> | — | **X** = nút đóng tab |
| **Nhảy thẳng vào Tree / Editor / Terminal** | <kbd>Space</kbd>+<kbd>1</kbd>/<kbd>2</kbd>/<kbd>3</kbd> | <kbd>Alt</kbd>+<kbd>1</kbd>/<kbd>2</kbd>/<kbd>3</kbd> hoặc <kbd>Ctrl</kbd>+<kbd>←↓↑→</kbd> | **1** = Tree, **2** = Editor, **3** = Terminal |
| **Chia màn hình dọc / ngang** | <kbd>Space</kbd>+<kbd>v</kbd> / <kbd>Space</kbd>+<kbd>h</kbd> | — | **V** = Vertical, **H** = Horizontal |
| **Đẩy dòng lên / xuống** | <kbd>Alt</kbd>+<kbd>↑</kbd> / <kbd>Alt</kbd>+<kbd>↓</kbd> | — | Y hệt VS Code |
| **Đóng khung / Thoát hết** | <kbd>Space</kbd>+<kbd>q</kbd> / <kbd>Space</kbd>+<kbd>Q</kbd> | `:qa` | `q` nhỏ = đóng 1 khung, `Q` hoa = thoát hết |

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

## 7. Phím tắt cấu hình riêng của bạn (Pure Black VS Code + AI Agents)

### 🌳 Cây thư mục bên trái (NvimTree)
* <kbd>Space</kbd> + <kbd>e</kbd> hoặc <kbd>Ctrl</kbd> + <kbd>b</kbd> hoặc <kbd>F2</kbd> : **Bật / Tắt cây thư mục bên trái**
* Khi con trỏ đang nằm trong cây thư mục:
  * <kbd>Enter</kbd> (hoặc click chuột) : Mở file / Mở rộng thư mục
  * <kbd>Ctrl</kbd> + <kbd>v</kbd> / <kbd>Ctrl</kbd> + <kbd>x</kbd> : Mở file ở khung chia dọc / ngang
  * <kbd>a</kbd> : Tạo file mới (**A**dd — thêm dấu `/` ở cuối để tạo thư mục mới)
  * <kbd>r</kbd> : Đổi tên (**R**ename)
  * <kbd>d</kbd> : Xóa file/thư mục (**D**elete)
  * <kbd>c</kbd> / <kbd>x</kbd> / <kbd>p</kbd> : **C**opy / Cắt (**X**) / Dán (**P**aste)
  * <kbd>R</kbd> : Làm mới (Refresh) cây thư mục

### 💻 Terminal tích hợp phía dưới (Bottom Terminal)
* <kbd>Space</kbd> + <kbd>t</kbd> hoặc <kbd>Ctrl</kbd> + <kbd>\\</kbd> hoặc <kbd>Alt</kbd> + <kbd>j</kbd> hoặc <kbd>F4</kbd> : **Bật / Ẩn Terminal bên dưới** (`Ctrl+\`, `Alt+j`, `F4` dùng được ở mọi chế độ)
* Khi đang gõ trong Terminal:
  * <kbd>Alt</kbd> + <kbd>2</kbd> hoặc <kbd>Ctrl</kbd> + <kbd>↑</kbd> : Nhảy lên khung code mà **không tắt** Terminal
  * <kbd>Esc</kbd> <kbd>Esc</kbd> (bấm 2 lần) : Thoát chế độ gõ để cuộn lên xem log / copy chữ
  * Gõ `exit` : Đóng hẳn phiên Terminal hiện tại

### 🤖 Thanh bên AI Agents bên phải (Claude / Codex / Agy / OpenCode)
* <kbd>Alt</kbd> + <kbd>a</kbd> hoặc <kbd>Space</kbd> + <kbd>a</kbd> + <kbd>a</kbd> : **Bật / Ẩn thanh Agent bên phải** (giữ nguyên session đang chạy nền)
* <kbd>Alt</kbd> + <kbd>4</kbd> : Nhảy thẳng vào thanh Agent *(trọn bộ: `Alt+1` Tree · `Alt+2` Editor · `Alt+3` Terminal · `Alt+4` Agent)*
* <kbd>Alt</kbd> + <kbd>[</kbd> / <kbd>Alt</kbd> + <kbd>]</kbd> : Chuyển nhanh sang Agent trước / tiếp theo (hoặc click trực tiếp trên thanh tiêu đề Agent)
* <kbd>Space</kbd> + <kbd>a</kbd> + <kbd>c</kbd> / <kbd>x</kbd> / <kbd>g</kbd> / <kbd>o</kbd> : Mở & tự động **resume** session cũ của **Claude / Codex / Agy / OpenCode**
* <kbd>Space</kbd> + <kbd>a</kbd> + <kbd>n</kbd> : Bắt đầu cuộc trò chuyện mới tinh (`[+New]`)

### 🔍 Tìm kiếm siêu tốc (Telescope)
* <kbd>Space</kbd> + <kbd>f</kbd> hoặc <kbd>Ctrl</kbd> + <kbd>p</kbd> : Tìm & mở file theo tên (**F**ind files)
* <kbd>Space</kbd> + <kbd>g</kbd> : Tìm kiếm chữ trong cả dự án (**G**rep — cần cài `ripgrep`)
* <kbd>Space</kbd> + <kbd>w</kbd> + <kbd>o</kbd> : Xem các file mở gần đây (**O**ld files)

### 💾 Tiến độ dự án (Tự động lưu & khôi phục theo từng thư mục)
* Khi mở `nvim` hoặc `nvim .` trong thư mục dự án, Neovim **tự động mở lại toàn bộ các tab, chia khung và dòng con trỏ cũ** của dự án đó, và **tự động lưu lại khi bạn thoát**.
* Lệnh thủ công khi cần: `:SessionSave`, `:SessionRestore`, `:SessionDelete`.

### 📑 Quản lý Tab, Chia màn hình & Hướng dẫn
* <kbd>Tab</kbd> / <kbd>Shift</kbd> + <kbd>Tab</kbd> : Chuyển sang tab file tiếp theo / trước đó
* <kbd>Space</kbd> + <kbd>x</kbd> : Đóng tab hiện tại
* <kbd>Space</kbd> + <kbd>v</kbd> / <kbd>Space</kbd> + <kbd>h</kbd> : Chia màn hình dọc (**V**ertical) / ngang (**H**orizontal)
* <kbd>Space</kbd> + <kbd>w</kbd> + <kbd>=</kbd> : Cân bằng kích thước các khung chia đôi đều nhau
* <kbd>Space</kbd> + <kbd>/</kbd> hoặc <kbd>Ctrl</kbd> + <kbd>/</kbd> : Bật / tắt comment dòng code
* <kbd>Space</kbd> + <kbd>?</kbd> hoặc <kbd>F1</kbd> : Mở bảng hướng dẫn sử dụng nhanh giữa màn hình
