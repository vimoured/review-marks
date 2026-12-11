# review-marks

Review marks are comments in the code for someone to come back to: you, or a
coding agent. A mark is a comment that starts with the marker `TODO(review)`,
or `TODO(review:<topic>)` to group it with others:

```python
def fetch(url):
    # TODO(review:retry): why not exponential backoff here?
    return get(url, retries=3)
```

A topic is letters, digits, `_` and `-`. Anything that can read a file finds
the marks, an agent with `git grep` too:

```sh
git grep -nE 'TODO\(review(:[A-Za-z0-9_-]+)?\)'
```

**Vim or Neovim:** tested on Vim 9.1 and newer. It's plain Vimscript, so it may
work on Neovim, but that's untested.

## Install

Needs [vim-place](https://github.com/vimoured/vim-place) (and so
[vim-fugitive](https://github.com/tpope/vim-fugitive)), and git.

```vim
Plug 'tpope/vim-fugitive'
Plug 'vimoured/vim-place'
Plug 'vimoured/review-marks'
```

## Use

| Command | What it does |
| --- | --- |
| `:ReviewMarks [topic]` | Every mark in the repository, or of that topic, in the quickfix list (`Review marks`), and opens it. Untracked files count, ignored ones don't. Outside a repository, the marks under the current directory. `<Tab>` completes the topics. |

It maps no keys. Map these:

| Map | What it does |
| --- | --- |
| `<Plug>(review-marks-next)` | The next mark in the buffer; with a count, that many on. |
| `<Plug>(review-marks-prev)` | The previous mark in the buffer. |
| `<Plug>(review-marks-add)` | Asks for a mark and puts it above the cursor's line (in visual mode, the selection's first line), as a comment (`'commentstring'`), indented like that line. The prompt starts with the marker you last typed there, so a topic carries on. `<Tab>` completes the marker of a topic in the repository. Text without a marker gets `TODO(review)`. |
| `<Plug>(review-marks-list)` | `:ReviewMarks`. |

```vim
nmap ]r <Plug>(review-marks-next)
nmap [r <Plug>(review-marks-prev)
nmap <leader>cm <Plug>(review-marks-add)
xmap <leader>cm <Plug>(review-marks-add)
nmap <leader>cM <Plug>(review-marks-list)
```

Moving between marks doesn't wrap around the end of the buffer: past the last
mark the cursor stays, and it says so.

## Pushing marks

Marks are meant to be done and deleted before the code leaves your machine.
The [dotfiles](https://github.com/roumail/dotfiles) refuse a push whose code
has marks with a git hook (committing them is fine); in this repository,
whose README and code name the marker, it's off:
`git config hook.review-marks.enabled false`.

## Tests

The specs in [vim-suite](https://github.com/vimoured/vim-suite) define what it
does: `test/review-marks.vim`.
