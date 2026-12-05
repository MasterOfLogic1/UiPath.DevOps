[CmdletBinding()]
param(
 [string[]]$ExistingVersions = @(),
 [ValidateSet('patch','minor','major')][string]$Increment='patch',
 [string]$BaseVersion='1.0.0'
)
$ErrorActionPreference='Stop'
$all=@($ExistingVersions | Where-Object { $_ -and $_.Trim() })
if ($all.Count -eq 0) { if($BaseVersion -notmatch '^\d+\.\d+\.\d+(?:\.\d+)?$'){throw 'Invalid base version'}; return $BaseVersion }
$normalized=foreach($v in $all) {
 if($v -notmatch '^\d+\.\d+\.\d+(?:\.\d+)?$'){throw "Invalid numeric version: $v"}
 $p=@($v.Split('.') | ForEach-Object { [int]$_ })
 while($p.Count -lt 4){ $p+=0 }
 [pscustomobject]@{A=$p[0];B=$p[1];C=$p[2];D=$p[3]}
}
$top=$normalized | Sort-Object -Property @{Expression='A';Descending=$true},@{Expression='B';Descending=$true},@{Expression='C';Descending=$true},@{Expression='D';Descending=$true} | Select-Object -First 1
$a=$top.A;$b=$top.B;$c=$top.C
switch($Increment){major{$a++;$b=0;$c=0} minor{$b++;$c=0} patch{$c++}}
return "$a.$b.$c"
