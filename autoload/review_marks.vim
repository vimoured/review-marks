" The marker, in Vim's regex and in git grep's (-E): TODO(review), or
" TODO(review:<topic>) with a topic of letters, digits, _ and -
let s:pattern = '\CTODO(review\%(:\([A-Za-z0-9_-]\+\)\)\=)'
let s:egrep = 'TODO\(review(:[A-Za-z0-9_-]+)?\)'

" What the add prompt starts with: the marker last typed there
let s:typed = 'TODO(review): '

function! s:error(msg) abort
  echohl ErrorMsg
  echomsg 'review-marks: ' . a:msg
  echohl None
endfunction

function! review_marks#jump(flags, count) abort
  let l:pos = getcurpos()
  for l:i in range(a:count)
    if !search(s:pattern, a:flags . 'W')
      call setpos('.', l:pos)
      return s:error('no review mark ' . (a:flags =~# 'b' ? 'before' : 'after') . ' this')
    endif
  endfor
  let l:there = getcurpos()
  call setpos('.', l:pos)
  normal! m'
  call setpos('.', l:there)
endfunction

function! review_marks#add(lnum) abort
  let l:text = input('Review mark: ', s:typed, 'custom,review_marks#complete_marker')
  if empty(l:text)
    return
  endif
  let l:marker = matchstr(l:text, '^' . s:pattern)
  if empty(l:marker)
    let l:marker = 'TODO(review)'
    let l:text = l:marker . ': ' . l:text
  endif
  let s:typed = l:marker . ': '
  call append(a:lnum - 1, matchstr(getline(a:lnum), '^\s*') . printf(&commentstring, l:text))
  call cursor(a:lnum, 1)
endfunction

" Every mark as [file, line, column, text], file relative to dir; git grep
" in a repository (untracked files too, not ignored ones), else under the
" current directory
function! s:marks() abort
  let l:place = roumail_place#get()
  let l:cmd = ['git', '-C', l:place.dir, 'grep', '-n', '--column', '-I', '-E', s:egrep]
  call insert(l:cmd, l:place.repo ? '--untracked' : '--no-index', 4)
  let l:marks = []
  for l:line in systemlist(join(map(l:cmd, 'shellescape(v:val)')))
    let l:m = matchlist(l:line, '^\(.\{-}\):\(\d\+\):\(\d\+\):\(.*\)$')
    call add(l:marks, {'filename': l:place.dir . '/' . l:m[1], 'lnum': str2nr(l:m[2]),
          \ 'col': str2nr(l:m[3]), 'text': l:m[4][l:m[3] - 1 :],
          \ 'topic': matchlist(l:m[4], s:pattern)[1]})
  endfor
  return l:marks
endfunction

function! review_marks#list(topic) abort
  let l:marks = filter(s:marks(), 'empty(a:topic) || v:val.topic ==# a:topic')
  if empty(l:marks)
    return s:error('no review marks' . (empty(a:topic) ? '' : ' of topic ' . a:topic))
  endif
  call setqflist([], ' ', {'title': 'Review marks' . (empty(a:topic) ? '' : ': ' . a:topic),
        \ 'items': l:marks})
  copen
endfunction

function! review_marks#complete(...) abort
  return join(uniq(sort(filter(map(s:marks(), 'v:val.topic'), '!empty(v:val)'))), "\n")
endfunction

function! review_marks#complete_marker(...) abort
  return join(map(split(review_marks#complete(), "\n"), '"TODO(review:" . v:val . "): "'), "\n")
endfunction
