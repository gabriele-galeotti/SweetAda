#!/usr/bin/env sh

#
# SweetAda GCC defines generator.
#
# Copyright (C) 2020-2026 Gabriele Galeotti
#
# This work is licensed under the terms of the MIT License.
# Please consult the LICENSE.txt file located in the top-level directory.
#

#
# Arguments:
# -c <cpu>          CPU type
# -e <toolchain_cc> (mandatory) *-cc executable to use for extracting defines
# $1                package name
# $2                output filename
# $3..$n            list of GCC macro define specifications
#
# Environment variables:
# VERBOSE
# BRIEFTEXT_WIDTH
#

#
# <GCC_define>:<Ada_identifier>:<type>:<specifier>
#
# GCC_define: macro name
# Ada_identifier: Ada identifier name
# type: Ada type (empty = untyped)
# specifier:
#  B - Boolean (soft): True if defined, else False
#  H - Boolean (hard): True if defined and <> 0, else False
#  N - constant/Integer: value, else -1
#  P - constant/Integer: value if > 0, else -1
#  S - String: value, else ""
#  U - String (unquoted): quoted value, else ""
#

# shellcheck disable=SC2086,SC2268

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
# convert_hex()                                                                #
#                                                                              #
################################################################################
convert_hex()
{
case $1 in
  0X*|0x*) printf "16#%X#\n" "$1" ;;
  *)       printf "%s\n" "$1" ;;
esac
return 0
}

################################################################################
# Main loop.                                                                   #
#                                                                              #
################################################################################

CPU=""
TOOLCHAIN_CC=""
PACKAGE_NAME=""
OUTPUT_FILENAME=""
DEFINES_LIST=""

#
# Parse command line arguments.
#
while [ $# -gt 0 ] ; do
  argument="$1"
  if [ "x"$(printf "%.1s" "${argument}") = "x-" ] ; then
    # "-" option
    case "${argument}" in
      "-c")
        shift
        CPU="$1"
        ;;
      "-e")
        shift
        TOOLCHAIN_CC="$1"
        ;;
      *)
        log_print_error "${SCRIPT_FILENAME}: *** Error: unknown option \"${argument}\"."
        exit 1
        ;;
    esac
  else
    # no "-" option
    if [ "x${PACKAGE_NAME}" = "x" ] ; then
      PACKAGE_NAME=$1
    elif [ "x${OUTPUT_FILENAME}" = "x" ] ; then
      OUTPUT_FILENAME=$1
    else
      DEFINES_LIST="${DEFINES_LIST} $1"
    fi
  fi
  shift
done

# check for toolchain tool
if [ "x${TOOLCHAIN_CC}" = "x" ] ; then
  log_print_error "${SCRIPT_FILENAME}: *** Error: no toolchain executable specified."
  exit 1
fi

# check for package name
if [ "x${PACKAGE_NAME}" = "x" ] ; then
  log_print_error "${SCRIPT_FILENAME}: *** Error: no package name specified."
  exit 1
fi

# check for output file
if [ "x${OUTPUT_FILENAME}" = "x" ] ; then
  log_print_error "${SCRIPT_FILENAME}: *** Error: no output filename specified."
  exit 1
fi

# check for defines list
if [ "x${DEFINES_LIST}" = "x" ] ; then
  log_print_error "${SCRIPT_FILENAME}: *** Error: no define specified."
  exit 1
fi

max_tmacro_length=0
max_type_length=16 # "AtomicOrder_Type"
for i in ${DEFINES_LIST} ; do
  IFS=':' read -r i_macro i_tmacro i_type i_spec << EOF
${i}
EOF
  if [ "x${i_macro}" = "x" ] || [ "x${i_tmacro}" = "x" ] ; then
    log_print_error "${SCRIPT_FILENAME}: *** Error: no define definition."
    exit 1
  fi
  case ${i_spec} in
    B|H|N|P|S|U)
      ;;
    *)
      log_print_error "${SCRIPT_FILENAME}: *** Error: no define specifier."
      exit 1
      ;;
  esac
  tm_length=${#i_tmacro}
  if [ $((tm_length)) -gt $((max_tmacro_length)) ] ; then
    max_tmacro_length=${tm_length}
  fi
  t_length=${#i_type}
  if [ $((t_length)) -gt $((max_type_length)) ] ; then
    max_type_length=${t_length}
  fi
done
if [ $((max_type_length)) -gt 0 ] ; then
  max_type_length=$((max_type_length+1))
fi

indent="   "
format_string="%-${max_tmacro_length}s : constant %-${max_type_length}s:= %s;"

gcc_output_raw=$(                                     \
                 printf "%s\n" "void ___(void) { }" | \
                 ${TOOLCHAIN_CC} -E -P -dM -          \
                )
exit_status=$?
if [ "${exit_status}" != "0" ] ; then
  log_print_error "${SCRIPT_FILENAME}: *** Error: GCC error."
  exit ${exit_status}
fi
gcc_output=$(                                                                     \
             printf "%s" "${gcc_output_raw}"                                    | \
             sed -e "s|^\(#define *\)\([A-Za-z_][0-9A-Za-z_]*\) *\(.*\)|\2=\3|" | \
             sed -e ":a" -e "N" -e "\$!ba" -e "s|\n|!|g"                          \
            )

NL=$(printf "\n%s" "_") ; NL=${NL%_}

gcc_defines_prologue=""
gcc_defines_cpu=""
gcc_defines=""
gcc_defines_AtomicOrder=""
gcc_defines_epilogue=""
AtomicOrder_Min="-1"
AtomicOrder_Max="-1"
compiler_is_llvm=""

gcc_defines_prologue=${gcc_defines_prologue}${NL}
gcc_defines_prologue=${gcc_defines_prologue}$(printf "%s\n" "pragma Style_Checks (Off);")${NL}
gcc_defines_prologue=${gcc_defines_prologue}${NL}
gcc_defines_prologue=${gcc_defines_prologue}$(printf "%s\n" "package ${PACKAGE_NAME}")${NL}
gcc_defines_prologue=${gcc_defines_prologue}$(printf "%s%s\n" "${indent}" "with Pure       => True,")${NL}
gcc_defines_prologue=${gcc_defines_prologue}$(printf "%s%s\n" "${indent}" "     SPARK_Mode => On")${NL}
gcc_defines_prologue=${gcc_defines_prologue}$(printf "%s\n" "is")${NL}
gcc_defines_prologue=${gcc_defines_prologue}${NL}

# special handling for MIPS
if [ "x${CPU}" = "xMIPS" ] ; then
  gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "MIPS_ISA_MIPS1    : constant := 1;")${NL}
  gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "MIPS_ISA_MIPS2    : constant := 2;")${NL}
  gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "MIPS_ISA_MIPS3    : constant := 3;")${NL}
  gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "MIPS_ISA_MIPS4    : constant := 4;")${NL}
  gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "MIPS_ISA_MIPS32   : constant := 32;")${NL}
  gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "MIPS_ISA_MIPS32R2 : constant := 33;")${NL}
  gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "MIPS_ISA_MIPS32R3 : constant := 34;")${NL}
  gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "MIPS_ISA_MIPS32R5 : constant := 36;")${NL}
  gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "MIPS_ISA_MIPS32R6 : constant := 37;")${NL}
  gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "MIPS_ISA_MIPS64   : constant := 64;")${NL}
  gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "MIPS_ISA_MIPS64R2 : constant := 65;")${NL}
  gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "MIPS_ISA_MIPS64R3 : constant := 66;")${NL}
  gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "MIPS_ISA_MIPS64R5 : constant := 68;")${NL}
  gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "MIPS_ISA_MIPS64R6 : constant := 69;")${NL}
  gcc_defines_cpu=${gcc_defines_cpu}${NL}
  gcc_output=$(
               printf "%s" "${gcc_output}"       | \
               sed -e "s|_MIPS_ISA_MIPS1|1|"       \
                   -e "s|_MIPS_ISA_MIPS2|2|"       \
                   -e "s|_MIPS_ISA_MIPS3|3|"       \
                   -e "s|_MIPS_ISA_MIPS4|4|"       \
                   -e "s|_MIPS_ISA_MIPS32|32|"     \
                   -e "s|_MIPS_ISA_MIPS32R2|33|"   \
                   -e "s|_MIPS_ISA_MIPS32R3|34|"   \
                   -e "s|_MIPS_ISA_MIPS32R5|36|"   \
                   -e "s|_MIPS_ISA_MIPS32R6|37|"   \
                   -e "s|_MIPS_ISA_MIPS64|64|"     \
                   -e "s|_MIPS_ISA_MIPS64R2|65|"   \
                   -e "s|_MIPS_ISA_MIPS64R3|66|"   \
                   -e "s|_MIPS_ISA_MIPS64R5|68|"   \
                   -e "s|_MIPS_ISA_MIPS64R6|69|"   \
              )
fi

for i in ${DEFINES_LIST} ; do
  IFS=':' read -r i_macro i_tmacro i_type i_spec << EOF
${i}
EOF
  BACKUP_IFS=${IFS}
  IFS='!'
  found=
  for d in ${gcc_output} ; do
    define="${d%%=*}"
    value="${d#*=}"
    if [ "${define}" = "__llvm__" ] && [ "${value}" = "1" ] ; then
      compiler_is_llvm="Y"
    fi
    if [ "${define}" = "${i_macro}" ] ; then
      found=Y
      break
    fi
  done
  IFS=${BACKUP_IFS}
  if [ "x${found}" = "xY" ] ; then
    case ${i_spec}${i_type} in
      BBoolean)          value="True" ;;
      HBoolean)          if [ $((value)) -ne 0 ] ; then value="True" ; else value="False" ; fi ;;
      N|NInteger)        if [ "x${value}" = "x" ] ; then value="-1" ; else value=$(convert_hex ${value}) ; fi ;;
      P|PInteger)        if [ $((value)) -lt 1 ] ; then value="-1" ; else value=$(convert_hex ${value}) ; fi ;;
      PIntOrChar)
        if [ ${value%"${value#?}"} = "'" ] ; then
          i_spec=""
          i_type="Character"
        else
          i_type="Integer"
        fi
        ;;
      SString)           if [ "x${value}" = "x" ] ; then value="\"\"" ; fi ;;
      UString)           if [ "x${value}" = "x" ] ; then value="\"\"" ; else value="\"${value}\"" ; fi ;;
      NAtomicOrder_Type)
        if [ "x${value}" = "x" ] ; then
          value="-1"
        else
          value=$(convert_hex ${value})
          if [ ${AtomicOrder_Min} = "-1" ] ; then AtomicOrder_Min=${value} ; fi
          if [ ${value} -lt ${AtomicOrder_Min} ] ; then AtomicOrder_Min=${value} ; fi
          if [ ${value} -gt ${AtomicOrder_Max} ] ; then AtomicOrder_Max=${value} ; fi
        fi
        ;;
      *)
        log_print_error "${SCRIPT_FILENAME}: *** Error: inconsistent define specification."
        exit 1
        ;;
    esac
  else
    case ${i_spec}${i_type} in
      BBoolean|HBoolean)     value="False" ;;
      N|NInteger|P|PInteger) value="-1" ;;
      Character)             value="'?'" ;;
      SString|UString)       value="\"\"" ;;
      NAtomicOrder_Type)     value="-1" ;;
      *)
        log_print_error "${SCRIPT_FILENAME}: *** Error: inconsistent define specification."
        exit 1
        ;;
    esac
  fi
  if [ "${i_spec}${i_type}" = "NAtomicOrder_Type" ] ; then
    gcc_defines_AtomicOrder=${gcc_defines_AtomicOrder}$(printf "%s${format_string}\n" "${indent}" "${i_tmacro}" "${i_type}" "${value}")${NL}
  else
    gcc_defines=${gcc_defines}$(printf "%s${format_string}\n" "${indent}" "${i_tmacro}" "${i_type}" "${value}")${NL}
  fi
done

gcc_defines=${gcc_defines}${NL}
gcc_defines=${gcc_defines}"${indent}""subtype AtomicOrder_Type is Integer range ${AtomicOrder_Min} .. ${AtomicOrder_Max};"${NL}
gcc_defines=${gcc_defines}${gcc_defines_AtomicOrder}

gcc_defines_epilogue=${gcc_defines_epilogue}${NL}
gcc_defines_epilogue=${gcc_defines_epilogue}$(printf "%s\n" "end ${PACKAGE_NAME};")${NL}

# special handling for ARM
if [ "x${CPU}" = "xARM" ] ; then
  if [ "x${compiler_is_llvm}" = "xY" ] ; then
    gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "ARM_ARCH_PROFILE_A : constant Character := 'A';")${NL}
    gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "ARM_ARCH_PROFILE_M : constant Character := 'M';")${NL}
    gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "ARM_ARCH_PROFILE_R : constant Character := 'R';")${NL}
    gcc_defines_cpu=${gcc_defines_cpu}${NL}
  else
    gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "ARM_ARCH_PROFILE_A : constant := 65;")${NL}
    gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "ARM_ARCH_PROFILE_M : constant := 77;")${NL}
    gcc_defines_cpu=${gcc_defines_cpu}$(printf "%s%s\n" "${indent}" "ARM_ARCH_PROFILE_R : constant := 82;")${NL}
    gcc_defines_cpu=${gcc_defines_cpu}${NL}
  fi
fi

printf "%s%s%s%s"           \
  "${gcc_defines_prologue}" \
  "${gcc_defines_cpu}"      \
  "${gcc_defines}"          \
  "${gcc_defines_epilogue}" \
  > ${OUTPUT_FILENAME}

if [ "x${VERBOSE}" = "xY" ] ; then
  log_print "${SCRIPT_FILENAME}: ${OUTPUT_FILENAME}: done."
else
  briefcommand=$(printf "%-*s" "${BRIEFTEXT_WIDTH}" "[GCCDEFINES]")
  log_print "${briefcommand} ${OUTPUT_FILENAME}"
fi

exit 0

