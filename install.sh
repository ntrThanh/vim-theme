#!/usr/bin/env bash
# ==============================================================================
# Setup script for Neovim / Vim configuration
# ==============================================================================

set -e

echo "🚀 Đang thiết lập cấu hình Neovim / Vim..."

# 1. Kiểm tra Neovim
if ! command -v nvim &>/dev/null; then
  echo "⚠️  Cảnh báo: Không tìm thấy 'nvim'. Vui lòng cài đặt Neovim (khuyên dùng >= 0.9.5 hoặc 0.10+)."
else
  echo "✅ Đã tìm thấy Neovim: $(nvim --version | head -n 1)"
fi

# 2. Tạo symlink cho file .vimrc dự phòng
if [ -f "$HOME/.config/nvim/.vimrc" ]; then
  ln -sf "$HOME/.config/nvim/.vimrc" "$HOME/.vimrc"
  echo "✅ Đã liên kết ~/.vimrc vào ~/.config/nvim/.vimrc"
fi

# 3. Kiểm tra Nerd Font
if command -v fc-list &>/dev/null; then
  if fc-list : family | grep -iq "Nerd Font"; then
    echo "✅ Đã phát hiện Nerd Font trên hệ thống."
  else
    echo "ℹ️  Mẹo: Bạn nên cài đặt Nerd Font (như JetBrainsMono Nerd Font) để hiển thị icon đẹp nhất."
  fi
fi

echo ""
echo "🎉 Hoàn tất cài đặt! Bây giờ bạn chỉ cần gõ 'nvim' hoặc 'vim' để sử dụng."
