#!/usr/bin/env fish

argparse commit-only -- $argv
cd ~/Assets/Obsidian

if set -q _flag_commit_only; or test (math "$(date +%s) - $(git log -1 --format=%ct)") -gt 300; and test -n "$(git status -s)"
    git stage .
    if not git commit -m "Vault backup $(date '+%Y/%m/%d %I:%M %p')."
        notify-send -t 2000 "Vault changes not saved."
        exit
    end
end

if set -q _flag_commit_only
    notify-send -t 2000 "Vault changes saved."
    exit
end

git fetch origin main
if test (git rev-list origin/main..HEAD --count) -gt 0
    if git push origin main
        notify-send -t 2000 "Vault changes save & pushed."
    else
        notify-send -t 2000 "Vault changes saved but couldn't be pushed."
    end
end
