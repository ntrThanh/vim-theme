" ==============================================================================
" Minimal Modern .vimrc (Fallback for Classic Vim)
" ==============================================================================

set nocompatible
filetype plugin indent on
syntax on

" Aesthetics & Colors
set background=dark
if has('termguicolors')
  set termguicolors
  highlight Normal guibg=#000000
  highlight NonText guibg=#000000
endif
set cursorline
set number
set ruler
set laststatus=2
set showcmd

" Indentation
set expandtab
set tabstop=2
set shiftwidth=2
set softtabstop=2
set autoindent
set smartindent

" Search & Behavior
set hlsearch
set incsearch
set ignorecase
set smartcase
set mouse=a
if has('clipboard')
  set clipboard=unnamedplus
endif
set updatetime=250
set backspace=indent,eol,start
set encoding=utf-8
