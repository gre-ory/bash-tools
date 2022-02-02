
#
# bash tools
#

#
# prompt
#

export PS1=' \e[1;34m\t\e[0m [    ] \e[38;5;226m\u@\h\e[38;5;40m:\w\a >\e[0m'

#
# alias
#

function d() {
    print-info "${PWD}"
}
function e() {
    env | grep "${1}"
}
function f() {
    find -name "*rc*" | sed 's/^\.\///'
}
function h() {
    history | grep "${1}"
}
alias l="ls -Al"
function p() {
    echo ${PATH} | split-lines ':'
}

alias grep='grep --color'
alias inc="git-include"

alias re-source="source ~/.bashrc"
