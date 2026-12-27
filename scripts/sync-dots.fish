#!/usr/bin/env fish
# Copy changes from ~/.config/<folder> into the matching folder of the dotfiles repo.
# Usage: fish sync-dots.fish [-n] [repo]     -n = only show what would be copied

argparse n/dry-run -- $argv; or exit 1
set repo ~/Documents/dot-files
set -q argv[1]; and set repo $argv[1]

if not test -d $repo
    echo "Repo not found: $repo"
    exit 1
end
if not command -q rsync
    echo "rsync is missing: sudo pacman -S rsync"
    exit 1
end

# backups, caches and private or generated files stay out of the repo
set excludes .git '*.bak' '*.bak-*' '*.bak.*' '*~' '*.swp' '*.log' '*.qsb' __pycache__ \
    cache Cache fish_variables .qmlls.ini
set opts -rpL --checksum --exclude=$excludes
set changed 0

for dir in $repo/*/
    set name (basename $dir)
    set source ~/.config/$name
    test -d $source; or continue
    # the whole folder is a symlink into the repo: nothing to copy
    test (path resolve $source) = (path resolve $repo/$name); and continue

    set files (rsync $opts --dry-run --itemize-changes $source/ $repo/$name/ | string match -r '^>f.*' | string replace -r '^\S+ ' '')
    set -q files[1]; or continue

    set changed (math $changed + 1)
    echo "$name:"
    printf '    %s\n' $files
    if not set -q _flag_dry_run
        rsync $opts $source/ $repo/$name/; or echo "    copying $name failed"
    end
end

if test $changed -eq 0
    echo "No differences."
else if set -q _flag_dry_run
    echo "Dry run: nothing copied."
else
    echo "Done. Check with: git -C $repo diff"
end
