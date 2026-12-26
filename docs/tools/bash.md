# Bash

## Basics

- prompts are a green `>` by default, and then `.` for additional lines, `?` for `select` prompts, and `+` for `set -x` lines. Above this prompt will be a line with some information, such as the current directory, which branch this is on (within a git repo), and which level of nested nix shell we're in (when using nix).
- The `cs` command is intended to replace both `cd` and `ls`. With an argument (ie. `cs ~`) it'll `cd` to that directory and then show additional info such as `ls`, `git status` (if in the root directory of a git repo), `hg status` (likewise with mercurial). Without an argument it'll act like `ls` with better defaults. `cs -` will go to the previous directory.
- Variations of `cs`: `cse` will also edit in neovim if the target is a file. `cz` will use yazi to move between directories. `mkcs` will make the target directory first if it doesn't exist. `tempcs` will create a new tmp directory and move to that.
- `q` will `exit` as a minor convenience. It's specifically `q` to mirror `magit`/`gitu` and similar tools, and it's also setup on things like the python repl, so `q` will quit pretty much everything.
- `__` can be used mid-pipe to comment something out, ie. `ls | __ sort -nr | grep .md` will still `ls | grep .md` but ignore the `sort -nr` since it's been commented out.

## Utilities

Some of these utilities are useful for configuring a terminal, others are generally useful utilities for working in bash, and some are just useful random scripts to solve tasks that come up every so often.

- `addfile` is a cli utility for making a copy of some predefined file. For example, `addfile .gitignore gitignore/latex` will copy over the `~/scripts/addfile_data/gitignore/latex` file (a .gitignore suited for LaTeX) and use it as `.gitignore` in the local directory.
- `args` and `nargs` will list each of the arguments of the command that follows it. `args` will just list each argument on a new line, `nargs` will include line numbers.
- `clears` will clear the screen, but preserve full history (unlike `clear`, and including what's currently on screen unlike `clear -x`).
- `copy` will copy text to the clipboard. It's meant to be a portable wrapper, so you can use it like `echo "hi" | copy` on any OS.
- `dict_search` will grab a word list and match each word against regex.
- `gen_password` will generate random (base64) characters. A number argument can be supplied to set the number of characters (default 8).
- `kanban` manages very simple kanban-like boards for project management, stored locally as markdown files. Intended for smaller personal projects.
- `list_paths` will list each entry in `$PATH` as well as how many files that directory contains.
- `notfetch` is a quick-and-simple alternative to `neofetch` and programs like it, because I didn't really like anything of the existing options.
- `on_dotfiles_install.sh` is a script that's meant to run on install. This will just install some key programs (ie. `git`, `emacs`) and set some default settings in gnome.
- `palette` will show the terminal's ANSI escape sequence colours, in a nice clean palette.
- `pyrun` lets you run python quickly. It's similar to `python -c` except that it shows the return of the last expression, ie. `pyrun "2+2"` shows `4` while `python -c "2+2"` outputs nothing. Meant for one-offs where the full REPL is excessive.
- `reload_bashrc` and `reload_inputrc` can be used to load any edits made to `.bashrc` and `.inputrc`.
- `replacements` will run a list of regex replacements on a file and output the resulting text, ie. `replacements example.txt smart_to_dumb` to turn smart quotes into regular `"` characters.
- `serve` will start a web server at the current directory and open it in a web browser.
- `show_prompts` will display each type of prompt (`$PS1-4`) as well as some information about them, useful for debugging.
- `snippets` will output a snippet, ie. `snippets math/infinity` for an infinity symbol.
- `todo` will open `.todo.txt` (a globally gitignored file) in neovim, to write down any personal todos or notes.
- `verbose` will show the commands run in the script argument (ie. `verbose palette`) via `set -x`.

## Nix Shells

- `_emacs` will start up emacs with any other programs it might use (ie. LSP servers).
- `_art` will provide various tools useful for making art assets (ie. krita, blender, aseprite, etc.).
