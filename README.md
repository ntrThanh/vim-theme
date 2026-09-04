# ⚡ Modern & Aesthetic Neovim / Vim Configuration

Bộ cấu hình Neovim / Vim được tối ưu hóa cho lập trình với giao diện hiện đại, tốc độ khởi động tức thì, hỗ trợ cây thư mục, terminal tích hợp, highlight cú pháp mạnh mẽ và theme **Tokyo Night** đẹp mắt.

---

## 📸 Điểm nổi bật

- **Chủ đề màu sắc**: **Tokyo Night** (`tokyonight`) tông màu xanh đêm hiện đại, tương phản sắc nét, bảo vệ mắt.
- **Thanh trạng thái**: **Statusline bo tròn** kết hợp icon Devicons từ JetBrainsMono Nerd Font.
- **Màn hình chào mừng**: **NvDash Dashboard** hiển thị logo nghệ thuật cùng menu phím tắt mở file nhanh.
- **Cây thư mục bên trái**: Tích hợp **NvimTree** với đường kẻ phân cấp (`indent_markers`) và trạng thái Git. Tự động mở khi vào một thư mục (`vim .`).
- **Terminal tích hợp**: Mở terminal dạng cửa sổ nổi (**Floating popup**), chia đôi ngang hoặc chia đôi dọc chỉ với 1 phím tắt.
- **Highlight cú pháp (Treesitter)**: Hỗ trợ sẵn các ngôn ngữ phổ biến (Lua, Vim, Python, Bash, JSON, Markdown, v.v.).
- **Cấu hình dự phòng**: Bao gồm cả file `.vimrc` cho Vim truyền thống với hỗ trợ 24-bit TrueColor, chuột và thụt dòng thông minh.

---

## 🚀 Cài đặt trên máy mới (Chỉ 1 lần clone là chạy)

### 1. Yêu cầu tiên quyết (Prerequisites)
- **Neovim** >= 0.9.5 (khuyên dùng 0.10+)
- **Git** & **Curl**
- **Nerd Font** (Khuyên dùng [JetBrainsMono Nerd Font](https://www.nerdfonts.com/font-downloads) để hiển thị đầy đủ các icon)
- Trình biên dịch C (`gcc`, `clang` hoặc `build-essential`) để Treesitter tự động biên dịch parser cú pháp.

### 2. Các bước cài đặt

Chỉ cần chạy các lệnh sau trong Terminal của bạn:

```bash
# 1. Sao lưu cấu hình cũ (nếu có)
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null
rm -rf ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim 2>/dev/null

# 2. Clone repository này về thư mục ~/.config/nvim
git clone <URL_REPO_GITHUB_CUA_BAN> ~/.config/nvim

# 3. Chạy script thiết lập (tạo symlink cho classic .vimrc)
bash ~/.config/nvim/install.sh

# 4. Mở Neovim (lazy.nvim sẽ tự động tải và cài đặt tất cả plugin chỉ trong vài giây)
nvim
```

---

## 📤 Hướng dẫn tải cấu hình này lên GitHub của bạn lần đầu

Nếu bạn muốn lưu trữ cấu hình này vào tài khoản GitHub cá nhân:

1. Tạo một repository mới trên GitHub (ví dụ đặt tên là `nvim-config` hoặc `dotfiles-nvim`, để chế độ **Public** hoặc **Private** tùy bạn, **không** tích chọn "Initialize with README").
2. Chạy các lệnh sau trong terminal:

```bash
cd ~/.config/nvim

# Thêm địa chỉ repo GitHub của bạn làm origin
git remote add origin https://github.com/<TEN_USER_GITHUB_CUA_BAN>/<TEN_REPO>.git

# Đẩy toàn bộ cấu hình lên nhánh main
git push -u origin main
```

---

## ⌨️ Bảng phím tắt tra cứu nhanh (Cheat Sheet)

Phím **Leader** mặc định là phím **Cách** (<kbd>Space</kbd>).

### 📁 1. Cây thư mục (NvimTree)
| Phím tắt | Chức năng |
| :--- | :--- |
| <kbd>Space</kbd> + <kbd>e</kbd> | **Bật / Tắt (Toggle) cây thư mục bên trái** |
| <kbd>F2</kbd> | Phím 1 chạm bật/tắt cây thư mục |
| <kbd>Ctrl</kbd> + <kbd>n</kbd> | Bật/tắt cây thư mục (phím tắt NvChad) |
| *Thao tác bên trong cây thư mục:* | |
| <kbd>Enter</kbd> hoặc <kbd>o</kbd> | Mở file / Mở hoặc đóng thư mục |
| <kbd>a</kbd> | Tạo file mới (thêm `/` ở cuối để tạo thư mục mới) |
| <kbd>r</kbd> | Đổi tên file / thư mục (Rename) |
| <kbd>d</kbd> | Xóa file / thư mục (Delete) |
| <kbd>c</kbd> | Copy file |
| <kbd>p</kbd> | Paste file |
| <kbd>q</kbd> | Đóng cây thư mục |

### 💻 2. Terminal tích hợp
| Phím tắt | Chức năng |
| :--- | :--- |
| <kbd>Space</kbd> + <kbd>t</kbd> + <kbd>t</kbd> *(hoặc <kbd>F4</kbd>, <kbd>Alt</kbd>+<kbd>i</kbd>)* | **Bật / Tắt Terminal nổi (Floating popup)** giữa màn hình |
| <kbd>Space</kbd> + <kbd>h</kbd> *(hoặc <kbd>Alt</kbd>+<kbd>h</kbd>)* | Mở Terminal chia ngang ở phía dưới (kiểu VS Code) |
| <kbd>Space</kbd> + <kbd>v</kbd> *(hoặc <kbd>Alt</kbd>+<kbd>v</kbd>)* | Mở Terminal chia dọc ở bên phải |
| Gõ `exit` trong terminal | Đóng hoàn toàn terminal |

### 🔍 3. Tìm kiếm file & Code (Telescope)
| Phím tắt | Chức năng |
| :--- | :--- |
| <kbd>Space</kbd> + <kbd>f</kbd> + <kbd>f</kbd> | Tìm file nhanh theo tên |
| <kbd>Space</kbd> + <kbd>f</kbd> + <kbd>w</kbd> | Tìm kiếm từ khóa / chuỗi code trong toàn bộ dự án (**Live Grep**) |
| <kbd>Space</kbd> + <kbd>f</kbd> + <kbd>o</kbd> | Mở danh sách các file mở gần đây |
| <kbd>Space</kbd> + <kbd>f</kbd> + <kbd>b</kbd> | Tìm kiếm các buffer / file đang mở |

### 🎨 4. Giao diện & Tiện ích
| Phím tắt | Chức năng |
| :--- | :--- |
| <kbd>Space</kbd> + <kbd>t</kbd> + <kbd>h</kbd> | **Đổi Theme trực tiếp** (Live preview: Catppuccin, OneDark, Dracula...) |
| <kbd>Space</kbd> + <kbd>c</kbd> + <kbd>h</kbd> | Mở bảng tra cứu tất cả phím tắt (**Cheatsheet**) |
| <kbd>Tab</kbd> / <kbd>Shift</kbd> + <kbd>Tab</kbd> | Chuyển đổi qua lại giữa các tab file |
| <kbd>Space</kbd> + <kbd>x</kbd> | Đóng tab file hiện tại |
| <kbd>Space</kbd> + <kbd>/</kbd> | Bật / tắt comment code nhanh |

---

## 🛠️ Cấu trúc thư mục

```
~/.config/nvim/
├── init.lua              # File khởi động chính
├── lazy-lock.json        # Khóa phiên bản các plugin (ổn định 100%)
├── install.sh            # Script tự động thiết lập
├── .vimrc                # Cấu hình dự phòng cho Vim truyền thống
└── lua/
    ├── core/             # Cấu hình lõi của NvChad
    ├── plugins/          # Danh sách plugin chính
    └── custom/           # 🌟 Toàn bộ tùy biến riêng của bạn
        ├── chadrc.lua    # Cấu hình theme Tokyo Night, Dashboard, UI
        ├── mappings.lua  # Phím tắt tùy biến (Tree, Terminal, v.v.)
        ├── plugins.lua   # Tùy biến tùy chọn plugin (NvimTree)
        └── init.lua      # Autocmds tự động mở Tree khi vào thư mục
```

---

*Chúc bạn có trải nghiệm lập trình mượt mà và thú vị với Vim / Neovim!*
