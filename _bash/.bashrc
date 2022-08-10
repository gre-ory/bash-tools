
#
# bash tools
#

#
# prompt
#

function current_branch() {
    BRANCH=$( git rev-parse --abbrev-ref HEAD 2> /dev/null | sed 's/.*\///g' )
    if [[ "${BRANCH}" != "" ]]; then
        echo " (${BRANCH})"
    fi
}

# export PS1=' \e[1;34m\t\e[0m :: \e[33m\u@\h\e[32m :: \w\a \e[35m$(current_branch)\e[32m> \e[0m'
export PS1=' \e[1;34m\t\e[0m [   ] \e[33m\u:\e[32m \w\a\e[35m$(current_branch)\e[32m > \e[0m'

#
# alias
#

function d() {
    print-info "${PWD}"
}
function e() {
    env | grep -i "${1}"
}
function f() {
    find -name "*rc*" | sed 's/^\.\///'
}
function h() {
    history | grep -i "${1}"
}
alias l="ls -Al"
function p() {
    echo ${PATH} | split-lines ':' | grep -i "${1}"
}

alias grep='grep --color'
alias inc="git-include"

alias re=regex

alias re-source="source ~/.bashrc"
alias rs="re-source"

function _ping() {
    ( ( ping -c 1 -W 1 "${1}" > /dev/null && print-ok "ping ${1}" ) || print-ko "ping ${1}" )
}
alias p8="_ping 8.8.8.8"
alias pa="_ping amadeus.com"

alias bump="github-bump-release"
alias pr="github-pull-request"
alias prs="github-pull-request all"
