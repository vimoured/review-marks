" review-marks: comments in the code that start with TODO(review) or
" TODO(review:<topic>), for someone (you, or an agent) to come back to.

" The repository's review marks (of topic, if given) in the quickfix list
command! -nargs=? -complete=custom,review_marks#complete
      \ ReviewMarks call review_marks#list(<q-args>)

" The next / previous mark in the buffer; a count moves that many
nnoremap <Plug>(review-marks-next) <Cmd>call review_marks#jump('', v:count1)<CR>
nnoremap <Plug>(review-marks-prev) <Cmd>call review_marks#jump('b', v:count1)<CR>
" A mark above the cursor's line, or the selection's first, as a comment;
" asks for its text
nnoremap <Plug>(review-marks-add) <Cmd>call review_marks#add(line('.'))<CR>
xnoremap <Plug>(review-marks-add) <Esc><Cmd>call review_marks#add(line("'<"))<CR>
nnoremap <Plug>(review-marks-list) <Cmd>ReviewMarks<CR>
