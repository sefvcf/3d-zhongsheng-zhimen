# Restore the current game without installing Python or Godot. Requires PowerShell 5.1+.
[CmdletBinding()] param([Parameter(Mandatory=$true)][string]$PartsDirectory,[string]$OutputDirectory=$PartsDirectory)
$ErrorActionPreference='Stop'
$parts=(Resolve-Path -LiteralPath $PartsDirectory).Path
$out=(Resolve-Path -LiteralPath $OutputDirectory).Path
$manifest=Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $parts 'CurrentExe-SplitManifest.json') | ConvertFrom-Json
$archive=@($manifest.archives)[0]
$expected='EC62A93F73EB9CBA6F985EA697424EEDDD93D23FE65E0EB5DABD9874904F938B'
if($archive.file -cne 'qinglan-windows-x64.exe' -or [int64]$archive.size -ne 781721032 -or $archive.sha256 -ne $expected -or @($archive.parts).Count -ne 8){throw 'Manifest is not the current verified game.'}
$dest=Join-Path $out 'qinglan-windows-x64.exe'
if(Test-Path -LiteralPath $dest){throw 'Output already exists. Choose another output directory; nothing was overwritten.'}
$files=@(); $number=0
foreach($p in $archive.parts){$number++;$name=('qinglan-windows-x64.exe.part{0:d3}' -f $number);if($p.file -cne $name){throw 'Unexpected part name or order.'};$src=Join-Path $parts $name;$i=Get-Item -LiteralPath $src;if($i.Length -ne [int64]$p.size -or (Get-FileHash -LiteralPath $src -Algorithm SHA256).Hash -ne $p.sha256){throw ('Part size or SHA-256 mismatch: '+$name)};$files+=$src}
$tmp=Join-Path $out ('.qinglan-restore-'+[guid]::NewGuid().ToString('N')+'.tmp')
try {
 $o=[IO.File]::Open($tmp,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
 try {foreach($src in $files){$f=[IO.File]::OpenRead($src);try{$f.CopyTo($o,1048576)}finally{$f.Dispose()}}} finally {$o.Dispose()}
 if((Get-Item -LiteralPath $tmp).Length -ne 781721032 -or (Get-FileHash -LiteralPath $tmp -Algorithm SHA256).Hash -ne $expected){throw 'Combined file did not match the verified EXE hash.'}
 [IO.File]::Move($tmp,$dest)
 Write-Output ('Verified original Windows game: '+$dest)
} finally {if(Test-Path -LiteralPath $tmp){[IO.File]::Delete($tmp)}}
