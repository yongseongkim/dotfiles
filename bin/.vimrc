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

" WSL의 clip.exe는 UTF-8을 CP949로 오인식해 한글이 깨지므로 win32yank.exe로 복사한다.
let s:clip = expand('~/.local/bin/win32yank.exe')
if executable(s:clip)
    augroup WSLYank
        autocmd!
        autocmd TextYankPost * if v:event.operator ==# 'y' | call system(shellescape(s:clip) . ' -i --crlf', @0) | endif
    augroup END
endif
