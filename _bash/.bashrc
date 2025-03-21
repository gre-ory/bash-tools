
#
# bash tools
#

#
# prompt
#

function current_branch() {
    # BRANCH=$( git rev-parse --abbrev-ref HEAD 2> /dev/null | sed 's/.*\///g' )
    BRANCH=$( git rev-parse --abbrev-ref HEAD 2> /dev/null )
    if [[ "${BRANCH}" != "" ]]; then
        echo " (${BRANCH})"
    fi
}

export PS1=' \[\e[1;34m\]\t\[\e[0m\]  [   ] \[\e[33m\]\u:\[\e[0m\] \[\e[32m\]\w\[\e[0m\]\[\e[35m\]$(current_branch)\[\e[0m\] > '

#
# colors
#

# avoid light green background on 777 directories
LS_COLORS="ln=01;93:ow=01;96"

#
# export display
#

# WSL2 ( not working )
# export DISPLAY=$( hostname ).local:0
export DISPLAY=:0
export DISPLAY=
# export DISPLAY=$( host `hostname --long` | print-n -1 ):0
# export DISPLAY=$( ip route list default | print-3 ):0.0
# # export DISPLAY=$( grep -m 1 nameserver /etc/resolv.conf | print-2 ):0.0
# export LIBGL_ALWAYS_INDIRECT=1
# export DISPLAY=$( route.exe print | grep 0.0.0.0 | head -1 | print-4 ):0.0

#
# which
#

function which() {
    typeset -f "$1"
    alias | regex "alias $1=.*"
    /usr/bin/which "$1"
}

#
# git
#

export GIT_TMP_DIR="${HOME}/.tmp/git"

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
    find -name "*$1*" | sed 's/^\.\///'
}
function h() {
    history | grep -i "${1}"
}
alias l="ls -Al"
function path() {
    echo ${PATH} | split-lines ':' | grep -i "${1}"
}
function p() {
    REALPATH=$( realpath ${PWD} )
    if [[ "${PWD}" == ${REALPATH} ]]; then
        echo "${PWD}"
    else
        echo "${PWD} $( color purple ":: ${REALPATH}" )"
    fi
}
function w() {
    type -a "${1}"
}

alias grep='grep --color'
alias inc="git-include"
alias lessr="less -R -\# 10"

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
alias prs="github-pull-request open"

alias unbuffer='stdbuf -o0'

alias cless="less --RAW-CONTROL-CHARS -\# 1"

function file-serve() {
    python3 -m http.server ${1:-9090}
}
