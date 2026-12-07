#!/usr/bin/env sh

#
# Extract a symbol value from an ELF file.
#
# Copyright (C) 2020-2026 Gabriele Galeotti
#
# This work is licensed under the terms of the MIT License.
# Please consult the LICENSE.txt file located in the top-level directory.
#

#
# Arguments:
# -e <toolchain_nm>  (mandatory) *-nm executable to use for listing symbols
# -p <prefix_string> (optional) string to output as prefix description
# $1                 symbol name
# $2                 input filename
#
# Environment variables:
# none
#

# shellcheck disable=SC2016,SC2268,SC2329

################################################################################
# Script initialization.                                                       #
#                                                                              #
################################################################################

SCRIPT_FILENAME=$(basename "$0")
LOG_FILENAME=""
if [ "x${LOG_FILENAME}" != "x" ] ; then
  rm -f "${LOG_FILENAME}"
  touch "${LOG_FILENAME}"
fi

################################################################################
# log_print()                                                                  #
#                                                                              #
################################################################################
log_print()
{
if [ "x${LOG_FILENAME}" != "x" ] ; then
  printf "%s\n" "$1" | tee -a "${LOG_FILENAME}"
else
  printf "%s\n" "$1"
fi
return 0
}

################################################################################
# log_print_error()                                                            #
#                                                                              #
################################################################################
log_print_error()
{
if [ "x${LOG_FILENAME}" != "x" ] ; then
  printf "%s\n" "$1" | tee -a "${LOG_FILENAME}" 1>&2
else
  printf "%s\n" "$1" 1>&2
fi
return 0
}

################################################################################
# Main loop.                                                                   #
#                                                                              #
################################################################################

PREFIX_STRING=""
TOOLCHAIN_NM=""
SYMBOL=""
INPUT_FILENAME=""

#
# Parse command line arguments.
#
while [ $# -gt 0 ] ; do
  argument="$1"
  if [ "x"$(printf "%.1s" "${argument}") = "x-" ] ; then
    # "-" option
    case "${argument}" in
      "-e")
        shift
        TOOLCHAIN_NM="$1"
        ;;
      "-p")
        shift
        PREFIX_STRING="$1"
        ;;
      *)
        log_print_error "${SCRIPT_FILENAME}: *** Error: unknown option \"${argument}\"."
        exit 1
        ;;
    esac
  else
    # no "-" option, start of elfsymbol filenames
    if [ "x${SYMBOL}" = "x" ] ; then
      SYMBOL=$1
    elif [ "x${INPUT_FILENAME}" = "x" ] ; then
      INPUT_FILENAME=$1
    else
      log_print_error "${SCRIPT_FILENAME}: *** Error: too many arguments."
      exit 1
    fi
  fi
  shift
done

# check for toolchain tool
if [ "x${TOOLCHAIN_NM}" = "x" ] ; then
  log_print_error "${SCRIPT_FILENAME}: *** Error: no toolchain executable specified."
  exit 1
fi

# check for symbol
if [ "x${SYMBOL}" = "x" ] ; then
  log_print_error "${SCRIPT_FILENAME}: *** Error: no symbol name specified."
  exit 1
fi

# check for input file
if [ "x${INPUT_FILENAME}" = "x" ] ; then
  log_print_error "${SCRIPT_FILENAME}: *** Error: no input file specified."
  exit 1
fi

AWK_SCRIPT='{ for (i = 1 ; i <= NF ; i++) { if ($i == "'"${SYMBOL}"'") { print $3 ; next } } }'
SYMBOL_VALUE=$(                                                                  \
               ${TOOLCHAIN_NM} --format=posix "${INPUT_FILENAME}" 2> /dev/null | \
               awk -- "${AWK_SCRIPT}"                                          | \
               head -n 1 | tr "[:lower:]" "[:upper:]"                            \
              )

if [ "x${SYMBOL_VALUE}" = "x" ] ; then
  log_print_error "${SCRIPT_FILENAME}: *** Error: no symbol \"$1\" found."
  exit 1
fi

printf "%s0x%s\n" "${PREFIX_STRING}" "${SYMBOL_VALUE}"

exit 0

