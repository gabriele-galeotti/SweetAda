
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
# Main loop.                                                                   #
#                                                                              #
################################################################################

$prefix_string = ""
$toolchain_nm = ""
$symbol = ""
$input_filename =""

#
# Parse command line arguments.
#
$argsindex = 0
while ($argsindex -lt $args.Length)
{
  if ($args[$argsindex][0] -eq "-")
  {
    $optionchar = $args[$argsindex].Substring(1)
    if ($optionchar -eq "e")
    {
      $argsindex++
      $toolchain_nm = $args[$argsindex]
    }
    elseif ($optionchar -eq "p")
    {
      $argsindex++
      $prefix_string = $args[$argsindex]
    }
    else
    {
      Write-Stderr "$($scriptname): *** Error: unknown option `"$($optionchar)`"."
      ExitWithCode 1
    }
  }
  else
  {
    if ([string]::IsNullOrEmpty($symbol))
    {
      $symbol = $args[$argsindex]
    }
    elseif ([string]::IsNullOrEmpty($input_filename))
    {
      $input_filename = $args[$argsindex]
    }
    else
    {
      Write-Stderr "$($scriptname): *** Error: too many arguments."
      ExitWithCode 1
    }
  }
  $argsindex++
}

# check for toolchain tool
if ([string]::IsNullOrEmpty($toolchain_nm))
{
  Write-Stderr "$($scriptname): *** Error: no toolchain executable specified."
  ExitWithCode 1
}

# check for symbol
if ([string]::IsNullOrEmpty($symbol))
{
  Write-Stderr "$($scriptname): *** Error: no symbol name specified."
  ExitWithCode 1
}

# check for input filename
if ([string]::IsNullOrEmpty($input_filename))
{
  Write-Stderr "$($scriptname): *** Error: no input file specified."
  ExitWithCode 1
}

$nm = $toolchain_nm.Split(" ", 2)[0]
$nm_args = $toolchain_nm.Split(" ", 2)[1]

$pinfo = New-Object System.Diagnostics.ProcessStartInfo
$pinfo.CreateNoWindow = $true
$pinfo.UseShellExecute = $false
$pinfo.RedirectStandardError = $true
$pinfo.RedirectStandardOutput = $true
$pinfo.FileName = $nm
$pinfo.Arguments = $nm_args + " --format=posix $($input_filename)"
$p = New-Object System.Diagnostics.Process
$p.StartInfo = $pinfo
try
{
  $p.Start() | Out-Null
  $stdout = $p.StandardOutput.ReadToEnd()
  $stderr = $p.StandardError.ReadToEnd()
  $p.WaitForExit()
  if ($p.ExitCode -ne 0)
  {
    Write-Stderr "$($scriptname): *** Error: executing $($nm)."
    ExitWithCode $p.ExitCode
  }
}
catch
{
  Write-Stderr "$($scriptname): *** Error: executing $($nm)."
  ExitWithCode 1
}

$lines = $stdout.Split($nl, [StringSplitOptions]::RemoveEmptyEntries)

$found = $false
foreach ($line in $lines)
{
  $symbolspec = $line.Split(" ", 4)
  if ($symbolspec[0] -eq $symbol)
  {
    $found = $true
    Write-Host "$($prefix_string)0x$($symbolspec[2].ToUpper())"
    break
  }
}
if (-not $found)
{
  Write-Stderr "$($scriptname): *** Error: no symbol `"$($symbol)`" found."
  ExitWithCode 1
}

ExitWithCode 0

