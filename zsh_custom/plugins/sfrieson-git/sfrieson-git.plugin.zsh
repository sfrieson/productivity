replaced() {
    echo "$1 was replaced. Use: \n$2 ${@:3}"
    $(exit 1)
}
alias gacm="replaced gacm gcam"
alias gs="git status -s"
alias gcm="git commit -m"
alias gamend="echo 'use gc! or gca!'"
alias gammend="echo 'use gc! or gca!'"
alias gmm='git fetch origin $(git_main_branch) && git merge origin/"$(git_main_branch)" --no-edit'
alias gbg='git branch | grep'
alias gpo='git push --set-upstream origin $(git_current_branch)'
alias gl='git log --oneline'
alias gmc='git merge --continue'
alias gcob='git checkout -b'
alias gcog='replaced gcog gswg'
alias gbl='git branch --list'
alias gsearch='git log -p -S'

### functions

# switch grepped branch
gswg() {
    gsw $(gbg $1)
}

# merge current into
gmi() {
    SOURCE_BRANCH=$(git_current_branch)
    git pull
    gco $1
    git merge --no-edit $SOURCE_BRANCH
    if [ $? -neq 0 ]; then
        git status --short
        echo "There are merge conflicts between $(git_current_branch) and $SOURCE_BRANCH"
    fi
}

# force delete branches that have been removed from remote
gbclean() {
    git fetch --prune || return $?

    local -a branches to_delete
    branches=("${(@f)$(git for-each-ref --format='%(refname:short) %(upstream:track)' refs/heads/ \
        | awk '$2 == "[gone]" {print $1}')}")

    if (( ! ${#branches[@]} )); then
        echo "No local branches with gone upstreams."
        return 0
    fi

    local current=$(git branch --show-current)
    local b
    for b in $branches; do
        if [[ $b == "$current" ]]; then
            echo "Skipping current branch: $b"
            continue
        fi
        to_delete+=("$b")
    done

    if (( ! ${#to_delete[@]} )); then
        return 0
    fi

    # using force delete -D because we use squash commits, which don't work with -d
    git branch -D -- "${to_delete[@]}"
}
