# Builds two files from pack.json:
#   "<name> <version>.mrpack"       for the Modrinth App. Servers that read .mrpack files can use it too.
#   "<name> Server <version>.zip"   a ready server folder: server mods, Fabric launcher and start scripts.
# "both", "client" and "server" say where a Modrinth mod goes. "local" jars go into both files.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$agent = 'modpack-builder'
$utf8 = New-Object Text.UTF8Encoding $false
$pack = Get-Content "$PSScriptRoot\pack.json" -Raw -Encoding UTF8 | ConvertFrom-Json
$cache = Join-Path ([IO.Path]::GetTempPath()) 'modpack-builder'
New-Item -ItemType Directory -Force $cache | Out-Null

function Add-Text($zip, $name, $text) {
    $s = $zip.CreateEntry($name).Open()
    $b = $utf8.GetBytes($text)
    $s.Write($b, 0, $b.Length); $s.Dispose()
}
function Add-File($zip, $file, $name) { [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file, $name) }

$files = @(); $serverJars = @()
foreach ($side in 'both', 'client', 'server') {
    foreach ($m in $pack.$side) {
        $all = Invoke-RestMethod "https://api.modrinth.com/v2/project/$($m.project)/version" -UserAgent $agent
        $v = $all | Where-Object { $_.version_number -eq $m.version -and $_.loaders -contains 'fabric' } | Select-Object -First 1
        if (-not $v) { throw "$($m.project) $($m.version) was not found" }
        if ($v.game_versions -notcontains $pack.minecraft) { "note: $($m.project) $($m.version) is not listed for $($pack.minecraft), test it" }
        $f = $v.files | Where-Object { $_.primary } | Select-Object -First 1
        if (-not $f) { $f = $v.files[0] }
        $files += [ordered]@{ path = "mods/$($f.filename)"; hashes = [ordered]@{ sha1 = $f.hashes.sha1; sha512 = $f.hashes.sha512 }
            env = [ordered]@{ client = $(if ($side -eq 'server') { 'unsupported' } else { 'required' }); server = $(if ($side -eq 'client') { 'unsupported' } else { 'required' }) }
            downloads = @($f.url); fileSize = $f.size }
        if ($side -ne 'client') {
            $jar = "$cache\$($f.hashes.sha1).jar"
            if (-not (Test-Path $jar)) { Invoke-WebRequest $f.url -OutFile $jar -UseBasicParsing -UserAgent $agent }
            if ((Get-FileHash $jar -Algorithm SHA512).Hash -ne $f.hashes.sha512) { Remove-Item $jar; throw "$($f.filename) was damaged while downloading" }
            $serverJars += , @($jar, "mods/$($f.filename)")
        }
    }
}

$index = [ordered]@{ formatVersion = 1; game = 'minecraft'; versionId = $pack.version; name = $pack.name; summary = $pack.summary
    files = $files; dependencies = [ordered]@{ minecraft = $pack.minecraft; 'fabric-loader' = $pack.fabricLoader } }
$out = "$PSScriptRoot\$($pack.name) $($pack.version).mrpack"
if (Test-Path $out) { Remove-Item $out }
$zip = [IO.Compression.ZipFile]::Open($out, 'Create')
try {
    Add-Text $zip 'modrinth.index.json' ($index | ConvertTo-Json -Depth 6)
    Add-File $zip "$PSScriptRoot\icon.png" 'overrides/icon.png'
    foreach ($l in $pack.local) { Add-File $zip "$PSScriptRoot\$l" "overrides/$l" }
    if (Test-Path "$PSScriptRoot\client") {
        foreach ($c in Get-ChildItem "$PSScriptRoot\client" -Recurse -File) {
            Add-File $zip $c.FullName ('client-overrides/' + $c.FullName.Substring("$PSScriptRoot\client\".Length).Replace('\', '/'))
        }
    }
} finally { $zip.Dispose() }
$out

$installer = (Invoke-RestMethod 'https://meta.fabricmc.net/v2/versions/installer' -UserAgent $agent | ForEach-Object { $_ } | Where-Object { $_.stable } | Select-Object -First 1).version
$launcher = "$cache\fabric-$($pack.minecraft)-$($pack.fabricLoader)-$installer.jar"
if (-not (Test-Path $launcher)) { Invoke-WebRequest "https://meta.fabricmc.net/v2/versions/loader/$($pack.minecraft)/$($pack.fabricLoader)/$installer/server/jar" -OutFile $launcher -UseBasicParsing -UserAgent $agent }
$out = "$PSScriptRoot\$($pack.name) Server $($pack.version).zip"
if (Test-Path $out) { Remove-Item $out }
$zip = [IO.Compression.ZipFile]::Open($out, 'Create')
try {
    Add-File $zip $launcher 'fabric-server-launch.jar'
    foreach ($j in $serverJars) { Add-File $zip $j[0] $j[1] }
    foreach ($l in $pack.local) { Add-File $zip "$PSScriptRoot\$l" $l }
    Add-Text $zip 'start.cmd' "@echo off`r`njava -Xms4G -Xmx4G -jar fabric-server-launch.jar nogui`r`npause`r`n"
    Add-Text $zip 'start.sh' "#!/bin/sh`ncd `"`$(dirname `"`$0`")`"`nexec java -Xms4G -Xmx4G -jar fabric-server-launch.jar nogui`n"
    Add-Text $zip 'README.txt' "$($pack.name) $($pack.version) server, Minecraft $($pack.minecraft)`r`n`r`n1. Install Java 25.`r`n2. Run start.cmd (Windows) or start.sh (Linux).`r`n3. The first start stops and asks you to accept Mojang's EULA in eula.txt.`r`n4. Start it again.`r`n`r`nUpdating: replace the whole mods folder and fabric-server-launch.jar. Keep world, config and server.properties.`r`n"
} finally { $zip.Dispose() }
$out
"$($files.Count + @($pack.local).Count) mods in total, $($serverJars.Count + @($pack.local).Count) on the server"