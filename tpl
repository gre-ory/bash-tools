#!/bin/bash

#
# options
#

# help
print_help () { 
    >&2 print-notice "usage: tpl ( -s <separator> ) <template with {}/{0}/{0-9}>"
}

# supported alias
SUPPORTED_ALIAS="eu us-east us-west apac data-exchange stg stg-job dev"
print_supported () {
    echo ${SUPPORTED_ALIAS}
}

# options

SEPARATOR=" "
VERBOSE="0"
while [[ "${1}" =~ ^- ]]; do
    case "${1}" in
        -h|--help)      print_help; exit 0 ;;
        -s|--separator) SEPARATOR="${2}"; shift;;
        -v|--verbose)   VERBOSE="1" ;;
        --)             shift; break;;
        *)              print-error "unknown option ${1}"; exit 1 ;;
    esac
    shift
done

TPL=${1:-"{}"}
TPL_CMD="echo \"$( echo $TPL | sed 's/"/\\"/g' | sed 's/{}/\$LINE/g' | sed 's/{0}/\$LINE/g' | sed -r 's/\{([0-9]+)\}/\$( echo \$LINE | print-n \1 \"\$SEPARATOR\" )/g' )\""
# print-info "tpl: ${TPL}"
# print-info "tpl_cmd: ${TPL_CMD}"

IFS=$'\n'
for LINE in $( cat "-" ); do
    eval $TPL_CMD
done
IFS=$' \t\n'
