[CmdletBinding()]
param(
 [string[]]$ExistingVersions=@(),
 [ValidateSet('patch','minor','major')][string]$Increment='patch',
 [string]$BaseVersion='1.0.0'
)
$ErrorActionPreference='Stop'
$items=@($ExistingVersions|Where-Object {-not [string]::IsNullOrWhiteSpace($_)})
if($items.Count -eq 0){
 if($BaseVersion -notmatch '^\d+\.\d+\.\d+(?:\.\d+)?$'){throw 'Invalid base version'}
 return $BaseVersion
}
$parsed=foreach($v in $items){
 if($v -notmatch '^\d+\.\d+\.\d+(?:\.\d+)?$'){throw "Invalid numeric version: $v"}
 $parts=@($v.Split('.')|ForEach-Object {[int]$_})
 while($parts.Count -lt 4){$parts+=0}
 [pscustomobject]@{A=$parts[0];B=$parts[1];C=$parts[2];D=$parts[3];Four=($v.Split('.').Count -eq 4)}
}
$max=$parsed|Sort-Object @{Expression='A';Descending=$true},@{Expression='B';Descending=$true},@{Expression='C';Descending=$true},@{Expression='D';Descending=$true}|Select-Object -First 1
$a=$max.A;$b=$max.B;$c=$max.C;$d=$max.D
$four=@($parsed|Where-Object Four).Count -gt 0
switch($Increment){
 'major' {$a++;$b=0;$c=0;$d=0}
 'minor' {$b++;$c=0;$d=0}
 'patch' {if($four){$d++}else{$c++}}
}
if($four){return "$a.$b.$c.$d"}
return "$a.$b.$c"
