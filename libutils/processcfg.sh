#!/usr/bin/env sh

#
# Process a configuration template file.
#
# Copyright (C) 2020-2026 Gabriele Galeotti
#
# This work is licensed under the terms of the MIT License.
# Please consult the LICENSE.txt file located in the top-level directory.
#

#
# Arguments:
# optional starting "-r", ignored
# $1 = input filename
# $2 = output filename
#
# Environment variables:
# VERBOSE
# BRIEFTEXT_WIDTH
# every variable referenced in the input file
#

# shellcheck disable=SC2034,SC2086,SC2181,SC2268,SC2295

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

#
# Basic input parameters check.
#
if [ "x$1" = "x-r" ] ; then
  shift
fi
INPUT_FILENAME="$1"
if [ "x${INPUT_FILENAME}" = "x" ] ; then
  log_print_error "${SCRIPT_FILENAME}: *** Error: no input file specified."
  exit 1
fi
OUTPUT_FILENAME="$2"
if [ "x${OUTPUT_FILENAME}" = "x" ] ; then
  log_print_error "${SCRIPT_FILENAME}: *** Error: no output file specified."
  exit 1
fi

#
# Gather "@"-delimited symbols from input file.
#
SYMBOLS=$(sed -n -e "s|.*\(@-\{0,1\}[_A-Za-z][_A-Za-z0-9]*@\).*| \1|p" "${INPUT_FILENAME}" 2> /dev/null)
if [ $? -ne 0 ] ; then
  log_print_error "${SCRIPT_FILENAME}: *** Error: in processing input file \"${INPUT_FILENAME}\"."
  exit 1
fi

#
# Perform variable substitution.
#
DATETIME=$(date "+%FT%T%z" 2> /dev/null)
printf "%s" "" > "${OUTPUT_FILENAME}" 2> /dev/null
if [ $? -ne 0 ] ; then
  log_print_error "${SCRIPT_FILENAME}: *** Error: in processing output file \"${OUTPUT_FILENAME}\"."
  exit 1
fi
while IFS= read -r textline ; do
  outputline="${textline}"
  for symbol in ${SYMBOLS} ; do
    if [ "${outputline#*${symbol}}" = "${outputline}" ] ; then
      continue
    fi
    variable=$(expr "${symbol}" : '@\(.*\)@')
    optional=
    case ${variable} in
      -*)
        variable=${variable#?}
        optional=Y
        ;;
      *)
        ;;
    esac
    value=$(/usr/bin/env sh -c "printf \"%s\" \"\${${variable}}\"" 2> /dev/null)
    if [ "x${value}" = "x" ] ; then
      if [ "x${optional}" != "xY" ] ; then
        log_print_error "${SCRIPT_FILENAME}: *** Warning: variable \"${variable}\" has no value."
      fi
    fi
    case ${value} in
      \"*\")
        stringvalue=$(printf "%s" "${value}" | sed -e "s|^\"\(.*\)\"\$|\1|")
        value="${stringvalue}"
        ;;
      0x*)
        hexvalue=$(printf "%s" "${value}" | sed -e "s|^0x||")
        value="16#${hexvalue}#"
        ;;
      *)
        ;;
    esac
    outputline=$(printf "%s" "${outputline}" | sed -e "s|${symbol}|${value}|")
  done
  if [ "${outputline}" != "<>" ] ; then
    printf "%s\n" "${outputline}" >> "${OUTPUT_FILENAME}" 2> /dev/null
    if [ $? -ne 0 ] ; then
      log_print_error "${SCRIPT_FILENAME}: *** Error: in processing output file \"${OUTPUT_FILENAME}\"."
      exit 1
    fi
  fi
done < "${INPUT_FILENAME}"

if [ "x${VERBOSE}" = "xY" ] ; then
  log_print "${SCRIPT_FILENAME}: ${OUTPUT_FILENAME}: done."
else
  briefcommand=$(printf "%-*s" "${BRIEFTEXT_WIDTH}" "[PROCESSCFG]")
  log_print "${briefcommand} ${OUTPUT_FILENAME}"
fi

exit 0

