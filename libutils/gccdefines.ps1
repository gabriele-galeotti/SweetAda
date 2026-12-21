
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

################################################################################
# Script initialization.                                                       #
#                                                                              #
################################################################################

$scriptname = $MyInvocation.MyCommand.Name
$nl = [Environment]::NewLine

################################################################################
# ExitWithCode()                                                               #
#                                                                              #
################################################################################
function ExitWithCode
{
  param($exitcode)
  $host.SetShouldExit($exitcode)
  exit $exitcode
}

################################################################################
# Write-Stderr()                                                               #
#                                                                              #
################################################################################
function Write-Stderr
{
  param([PSObject]$inputobject)
  $outf = if ($host.Name -eq "ConsoleHost")
  {
    [Console]::Error.WriteLine
  }
  else
  {
    $host.UI.WriteErrorLine
  }
  if ($inputobject)
  {
    [void]$outf.Invoke($inputobject.ToString())
  }
  else
  {
    [string[]]$lines = @()
    $input | % { $lines += $_.ToString() }
    [void]$outf.Invoke($lines -Join $nl)
  }
}

################################################################################
# GetEnvVar()                                                                  #
#                                                                              #
################################################################################

$GetEnvironmentVariable_signature = @'
[DllImport("kernel32.dll", CharSet = CharSet.Auto, SetLastError = true)]
public static extern uint
GetEnvironmentVariable(
  string lpName,
  System.Text.StringBuilder lpBuffer,
  uint nSize
  );
'@
Add-Type                                              `
  -MemberDefinition $GetEnvironmentVariable_signature `
  -Name "Win32GetEnvironmentVariable"                 `
  -Namespace Win32

$gev_buffer_size = 4096
$gev_buffer = [System.Text.StringBuilder]::new($gev_buffer_size)

function GetEnvVar
{
  param([string]$varname)
  if (-not (Test-Path Env:$varname))
  {
    return [string]::Empty
  }
  else
  {
    if ([System.Environment]::OSVersion.Platform -eq "Win32NT")
    {
      $nchars = [Win32.Win32GetEnvironmentVariable]::GetEnvironmentVariable(
                  $varname,
                  $gev_buffer,
                  [uint32]$gev_buffer_size
                  )
      if ($nchars -gt $gev_buffer_size)
      {
        Write-Stderr "$($scriptname): *** Error: GetEnvVar: buffer size < $($nchars)."
        ExitWithCode 1
      }
      return [string]$gev_buffer
    }
    else
    {
      return [string][Environment]::GetEnvironmentVariable($varname)
    }
  }
}

################################################################################
# ConvertHex()                                                                 #
#                                                                              #
################################################################################
function ConvertHex
{
  param($inputvalue)
  if ($inputvalue.StartsWith("0X") -or $inputvalue.StartsWith("0x"))
  {
    $outputvalue = "16#" + ($inputvalue -Replace "0X" -Replace "0x") + "#"
  }
  else
  {
    $outputvalue = $inputvalue
  }
  return $outputvalue
}

################################################################################
# Main loop.                                                                   #
#                                                                              #
################################################################################

# check environment variable for verbosity
$verbose = $(GetEnvVar VERBOSE)

$cpu = ""
$toolchain_cc = ""
$package_name = ""
$output_filename = ""
$defines_list = ""

#
# Parse command line arguments.
#
$argsindex = 0
while ($argsindex -lt $args.Length)
{
  if ($args[$argsindex][0] -eq "-")
  {
    $optionchar = $args[$argsindex].Substring(1)
    if ($optionchar -eq "c")
    {
      $argsindex++
      $cpu = $args[$argsindex]
    }
    elseif ($optionchar -eq "e")
    {
      $argsindex++
      $toolchain_cc = $args[$argsindex]
    }
    else
    {
      Write-Stderr "$($scriptname): *** Error: unknown option `"$($optionchar)`"."
      ExitWithCode 1
    }
  }
  else
  {
    if ([string]::IsNullOrEmpty($package_name))
    {
      $package_name = $args[$argsindex]
    }
    elseif ([string]::IsNullOrEmpty($output_filename))
    {
      $output_filename = $args[$argsindex]
    }
    else
    {
      $defines_list = $defines_list + " $($args[$argsindex])"
    }
  }
  $argsindex++
}

# check for toolchain tool
if ([string]::IsNullOrEmpty($toolchain_cc))
{
  Write-Stderr "$($scriptname): *** Error: no toolchain executable specified."
  ExitWithCode 1
}

# check for package name
if ([string]::IsNullOrEmpty($package_name))
{
  Write-Stderr "$($scriptname): *** Error: no package name specified."
  ExitWithCode 1
}

# check for output file
if ([string]::IsNullOrEmpty($output_filename))
{
  Write-Stderr "$($scriptname): *** Error: no output filename specified."
  ExitWithCode 1
}

# check for defines list
$defines_list = $defines_list.Trim().Split(" ")
if ($defines_list.Length -lt 1)
{
  Write-Stderr "$($scriptname): *** Error: no define specified."
  ExitWithCode 1
}

$max_tmacro_length = 0
$max_type_length = "AtomicOrder_Type".Length
foreach ($i in $defines_list)
{
  $i_splitted = $i.Split(":")
  $macro  = $i_splitted[0]
  $tmacro = $i_splitted[1]
  $type   = $i_splitted[2]
  $spec   = $i_splitted[3]
  if ([string]::IsNullOrEmpty($macro) -or [string]::IsNullOrEmpty($tmacro))
  {
    Write-Stderr "$($scriptname): *** Error: no define definition."
    ExitWithCode 1
  }
  switch ($spec)
  {
    { ($_ -eq "B") -or ($_ -eq "H") -or ($_ -eq "N") -or ($_ -eq "P") -or ($_ -eq "S") -or ($_ -eq "U") }
      { }
    default
      {
        Write-Stderr "$($scriptname): *** Error: no define specifier."
        ExitWithCode 1
      }
  }
  if ($tmacro.Length -gt $max_tmacro_length)
  {
    $max_tmacro_length = $tmacro.Length
  }
  if ($type.Length -gt $max_type_length)
  {
    $max_type_length = $type.Length
  }
}
if ($max_type_length -gt 0)
{
  $max_type_length++
}

$indent = "   "

$gcc = $toolchain_cc.Split(" ", 2)[0]
$gcc_args = $toolchain_cc.Split(" ", 2)[1]

$pinfo = New-Object System.Diagnostics.ProcessStartInfo
$pinfo.CreateNoWindow = $true
$pinfo.UseShellExecute = $false
$pinfo.RedirectStandardInput = $true
$pinfo.RedirectStandardError = $true
$pinfo.RedirectStandardOutput = $true
$pinfo.FileName = $gcc
$pinfo.Arguments = $gcc_args + " -E -P -dM -"
$p = New-Object System.Diagnostics.Process
$p.StartInfo = $pinfo
try
{
  $p.Start() | Out-Null
  $stdin = $p.StandardInput
  $stdin.WriteLine("void ___(void) {}")
  if ($stdin)
  {
    $stdin.Close()
  }
  $stdout = $p.StandardOutput.ReadToEnd()
  $stderr = $p.StandardError.ReadToEnd()
  $p.WaitForExit()
  if ($p.ExitCode -ne 0)
  {
    Write-Stderr "$($scriptname): *** Error: executing $($gcc)."
    ExitWithCode $p.ExitCode
  }
}
catch
{
  Write-Stderr "$($scriptname): *** Error: executing $($gcc)."
  ExitWithCode 1
}
$gcc_output_raw = $stdout
$gcc_output = $gcc_output_raw.Split($nl, [StringSplitOptions]::RemoveEmptyEntries)

$gcc_defines_prologue = ""
$gcc_defines_cpu = ""
$gcc_defines = ""
$gcc_defines_AtomicOrder = ""
$gcc_defines_epilogue = ""
[int]$AtomicOrder_Min = -1
[int]$AtomicOrder_Max = -1
$compiler_is_llvm = $false

$gcc_defines_prologue += $nl
$gcc_defines_prologue += "pragma Style_Checks (Off);" + $nl
$gcc_defines_prologue += $nl
$gcc_defines_prologue += "package $($package_name)" + $nl
$gcc_defines_prologue += "$($indent)with Pure       => True," + $nl
$gcc_defines_prologue += "$($indent)     SPARK_Mode => On" + $nl
$gcc_defines_prologue += "is" + $nl
$gcc_defines_prologue += $nl

# special handling for MIPS
if ($cpu -eq "MIPS")
{
  $gcc_defines_cpu += "$($indent)MIPS_ISA_MIPS1    : constant := 1;" + $nl
  $gcc_defines_cpu += "$($indent)MIPS_ISA_MIPS2    : constant := 2;" + $nl
  $gcc_defines_cpu += "$($indent)MIPS_ISA_MIPS3    : constant := 3;" + $nl
  $gcc_defines_cpu += "$($indent)MIPS_ISA_MIPS4    : constant := 4;" + $nl
  $gcc_defines_cpu += "$($indent)MIPS_ISA_MIPS32   : constant := 32;" + $nl
  $gcc_defines_cpu += "$($indent)MIPS_ISA_MIPS32R2 : constant := 33;" + $nl
  $gcc_defines_cpu += "$($indent)MIPS_ISA_MIPS32R3 : constant := 34;" + $nl
  $gcc_defines_cpu += "$($indent)MIPS_ISA_MIPS32R5 : constant := 36;" + $nl
  $gcc_defines_cpu += "$($indent)MIPS_ISA_MIPS32R6 : constant := 37;" + $nl
  $gcc_defines_cpu += "$($indent)MIPS_ISA_MIPS64   : constant := 64;" + $nl
  $gcc_defines_cpu += "$($indent)MIPS_ISA_MIPS64R2 : constant := 65;" + $nl
  $gcc_defines_cpu += "$($indent)MIPS_ISA_MIPS64R3 : constant := 66;" + $nl
  $gcc_defines_cpu += "$($indent)MIPS_ISA_MIPS64R5 : constant := 68;" + $nl
  $gcc_defines_cpu += "$($indent)MIPS_ISA_MIPS64R6 : constant := 69;" + $nl
  $gcc_defines_cpu += $nl
  $gcc_output = $gcc_output                          `
                  -Replace "_MIPS_ISA_MIPS1","1"     `
                  -Replace "_MIPS_ISA_MIPS2","2"     `
                  -Replace "_MIPS_ISA_MIPS3","3"     `
                  -Replace "_MIPS_ISA_MIPS4","4"     `
                  -Replace "_MIPS_ISA_MIPS32","32"   `
                  -Replace "_MIPS_ISA_MIPS32R2","33" `
                  -Replace "_MIPS_ISA_MIPS32R3","34" `
                  -Replace "_MIPS_ISA_MIPS32R5","36" `
                  -Replace "_MIPS_ISA_MIPS32R6","37" `
                  -Replace "_MIPS_ISA_MIPS64","64"   `
                  -Replace "_MIPS_ISA_MIPS64R2","65" `
                  -Replace "_MIPS_ISA_MIPS64R3","66" `
                  -Replace "_MIPS_ISA_MIPS64R5","68" `
                  -Replace "_MIPS_ISA_MIPS64R6","69" `
}

foreach ($i in $defines_list)
{
  $i_splitted = $i.Split(":")
  $i_macro  = $i_splitted[0]
  $i_tmacro = $i_splitted[1]
  $i_type   = $i_splitted[2]
  $i_spec   = $i_splitted[3]
  $mseparator = " " * ($max_tmacro_length - $i_tmacro.Length)
  $tseparator = " " * ($max_type_length - $i_type.Length)
  $found = ""
  foreach ($line in $gcc_output)
  {
    $define = $line.Split(" ", 3)
    $macro = $define[1]
    $value = $define[2]
    if (($macro -eq "__llvm__") -and ($value -eq 1))
    {
      $compiler_is_llvm = $true
    }
    if ($i_macro -eq $macro)
    {
      $found = "Y"
      if ($i_type -eq "IntOrChar")
      {
        if ($value.StartsWith("'"))
        {
          $i_spec = ""
          $i_type = "Character"
        }
        else
        {
          $i_type = "Integer"
        }
      }
      switch ("$($i_spec)$($i_type)")
      {
        { $_ -eq "BBoolean" }
          { $value = "True" }
        { $_ -eq "HBoolean" }
          { if ($value -ne 0) { $value = "True" } else { $value = "False" } }
        { ($_ -eq "N") -or ($_ -eq "NInteger") }
          { if ([string]::IsNullOrEmpty($value)) { $value = "-1" } else { $value = $(ConvertHex $value) } }
        { ($_ -eq "P") -or ($_ -eq "PInteger") }
          { if ([int]$value -lt 1) { $value = "-1" } else { $value = $(ConvertHex $value) } }
        { $_ -eq "Character" }
          { }
        { $_ -eq "SString" }
          { if ([string]::IsNullOrEmpty($value)) { $value = "`"`"" } }
        { $_ -eq "UString" }
          { if ([string]::IsNullOrEmpty($value)) { $value = "`"`"" } else { $value = "`"$value`"" } }
        { $_ -eq "NAtomicOrder_Type" }
          { if ([string]::IsNullOrEmpty($value))
            {
              $value = "-1"
            }
            else
            {
              $value = $(ConvertHex $value)
              if ($AtomicOrder_Min -eq -1) { $AtomicOrder_Min = $value }
              if ($value -lt $AtomicOrder_Min) { $AtomicOrder_Min = $value }
              if ($value -gt $AtomicOrder_Max) { $AtomicOrder_Max = $value }
            }
          }
        default
          {
            Write-Stderr "$($scriptname): *** Error: inconsistent define specification."
            ExitWithCode 1
          }
      }
      break
    }
  }
  if ([string]::IsNullOrEmpty($found))
  {
    switch ("$($i_spec)$($i_type)")
    {
      { ($_ -eq "BBoolean") -or ($_ -eq "HBoolean") }
        { $value = "False" }
      { ($_ -eq "N")                 -or `
        ($_ -eq "NInteger")          -or `
        ($_ -eq "P")                 -or `
        ($_ -eq "PInteger")          -or `
        ($_ -eq "NAtomicOrder_Type") }
        { $value = "-1" }
      { ($_ -eq "Character") }
        { $value = "?" }
      { ($_ -eq "SString") -or ($_ -eq "UString") }
        { $value = "`"`"" }
      default
      {
        Write-Stderr "$($scriptname): *** Error: inconsistent define specification."
        ExitWithCode 1
      }
    }
  }
  $declstring = `
    "$($indent)$($i_tmacro)$($mseparator) : constant $($i_type)$($tseparator):= $($value);"
  if ("$($i_spec)$($i_type)" -eq "NAtomicOrder_Type")
  {
    $gcc_defines_AtomicOrder += "$($declstring)" + $nl
  }
  else
  {
    $gcc_defines += "$($declstring)" + $nl
  }
}

$gcc_defines += $nl
$gcc_defines += "$($indent)subtype AtomicOrder_Type is Integer range $($AtomicOrder_Min) .. $($AtomicOrder_Max);" + $nl
$gcc_defines += $gcc_defines_AtomicOrder

$gcc_defines_epilogue += $nl
$gcc_defines_epilogue += "end $($package_name);" + $nl

# special handling for ARM
if ($cpu -eq "ARM")
{
  if ($compiler_is_llvm)
  {
    $gcc_defines_cpu += "$($indent)ARM_ARCH_PROFILE_A : constant Character := 'A';" + $nl
    $gcc_defines_cpu += "$($indent)ARM_ARCH_PROFILE_M : constant Character := 'M';" + $nl
    $gcc_defines_cpu += "$($indent)ARM_ARCH_PROFILE_R : constant Character := 'R';" + $nl
    $gcc_defines_cpu += $nl
  }
  else
  {
    $gcc_defines_cpu += "$($indent)ARM_ARCH_PROFILE_A : constant := 65;" + $nl
    $gcc_defines_cpu += "$($indent)ARM_ARCH_PROFILE_M : constant := 77;" + $nl
    $gcc_defines_cpu += "$($indent)ARM_ARCH_PROFILE_R : constant := 82;" + $nl
    $gcc_defines_cpu += $nl
  }
}

try
{
  Remove-Item -Path $output_filename -Force -ErrorAction Ignore
  New-Item -Name $output_filename -ItemType File | Out-Null
  Add-Content -Path $output_filename -Value ( `
    $gcc_defines_prologue                   + `
    $gcc_defines_cpu                        + `
    $gcc_defines                            + `
    $gcc_defines_epilogue                     `
    ) -NoNewLine
}
catch
{
  Write-Stderr "$($scriptname): *** Error: writing $($output_filename)."
  ExitWithCode 1
}

if ($verbose -eq "Y")
{
  Write-Host "$($scriptname): $($output_filename): done."
}
else
{
  $briefcommand = "[GCCDEFINES]".PadRight($(GetEnvVar "BRIEFTEXT_WIDTH"), " ")
  Write-Host "$($briefcommand) $($output_filename)"
}

ExitWithCode 0

