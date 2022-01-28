#!/bin/bash

#
# options
#

SEPARATOR=" "
VERBOSE="0"

OPTIND=1
while getopts 's:v' OPTION; do
  case "${OPTION}" in
    s) SEPARATOR="$OPTARG" ;;
    v) VERBOSE="1" ;;
    *) print-ok "wrong option!" ; exit 1 ;;
  esac
done
shift $((OPTIND-1))
[ "${1:-}" = "--" ] && shift

TPL=${1:-"{}"}
TPL_CMD="echo \"$( echo $TPL | sed 's/"/\\"/g' | sed 's/{}/\$LINE/g' | sed 's/{0}/\$LINE/g' | sed -r 's/\{([0-9]+)\}/\$( echo \$LINE | print-n \1 \"\$SEPARATOR\" )/g' )\""
# print-info "tpl: ${TPL}"
# print-info "tpl_cmd: ${TPL_CMD}"

IFS=$'\n'
for LINE in $( cat "-" ); do
    eval $TPL_CMD
done
IFS=$' \t\n'
