set nocompatible

call plug#begin()
Plug 'easymotion/vim-easymotion'
Plug 'mg979/vim-visual-multi', {'branch': 'master'}
call plug#end()

set encoding=utf-8

set number
set numberwidth=5
set ruler
set autoindent
set expandtab
set tabstop=4
set shiftwidth=4
set clipboard+=unnamed

let s:clip = '/mnt/c/Windows/System32/clip.exe'
if executable(s:clip)
    augroup WSLYank
        autocmd!
        autocmd TextYankPost * if v:event.operator ==# 'y' | call system(s:clip, @0) | endif
    augroup END
endif
