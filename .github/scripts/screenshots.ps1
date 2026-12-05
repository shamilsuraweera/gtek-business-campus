# Loads sample data into the container left by build-and-test.ps1 and captures the pages.
$ErrorActionPreference = 'Stop'
Import-Module BcContainerHelper

$containerName = 'gbclms-bld'
$baseFolder = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$password = ConvertTo-SecureString $env:BC_PASSWORD -AsPlainText -Force
$credential = New-Object pscredential $env:BC_USER, $password

try {
    # BcContainerHelper always shares this folder with the container.
    $shared = Join-Path $bcContainerHelperConfig.hostHelperFolder "Extensions\$containerName\demo"
    New-Item $shared -ItemType Directory -Force | Out-Null
    Copy-Item (Join-Path $baseFolder 'screenshots/demo/*') $shared -Recurse -Force

    $appFile = Compile-AppInBcContainer -containerName $containerName -credential $credential `
        -appProjectFolder $shared -appOutputFolder (Join-Path $shared 'output') `
        -appSymbolsFolder (Join-Path $shared '.alpackages')
    Publish-BcContainerApp -containerName $containerName -appFile $appFile -skipVerification -sync -install

    $url = (Get-BcContainerServerConfiguration -ContainerName $containerName).PublicWebBaseUrl
    $hostName = ([uri]$url).Host
    $ip = Get-BcContainerIpAddress -containerName $containerName
    Add-Content "$env:windir\System32\drivers\etc\hosts" "`n$ip $hostName"

    $tools = Join-Path $env:RUNNER_TEMP 'playwright'
    New-Item $tools -ItemType Directory -Force | Out-Null
    Push-Location $tools
    npm init -y | Out-Null
    npm install playwright@1
    npx playwright install chromium
    Pop-Location

    $env:NODE_PATH = Join-Path $tools 'node_modules'
    $env:BC_URL = $url
    $env:SHOT_DIR = Join-Path $baseFolder '.screenshots'
    node (Join-Path $baseFolder 'screenshots/capture.js')
    if ($LASTEXITCODE -ne 0) {
        # Report the server's own errors, which the sign-in page hides.
        $events = Invoke-ScriptInBcContainer -containerName $containerName -scriptblock {
            Get-WinEvent -FilterHashtable @{ LogName = 'Application'; Level = 1, 2, 3; StartTime = (Get-Date).AddMinutes(-30) } -ErrorAction SilentlyContinue |
                Where-Object { $_.Message -notmatch 'ThreadPoolStarvation' } |
                Select-Object -First 8 |
                ForEach-Object { "$($_.ProviderName): $($_.Message)" }
        }
        foreach ($entry in $events) {
            $text = $entry -replace "`r?`n", ' '
            Write-Host "::notice title=Container event::$($text.Substring(0, [Math]::Min(900, $text.Length)))"
        }
        throw 'Some screenshots failed.'
    }
}
catch {
    Write-Host "::error title=Screenshot step::$($_.Exception.Message -replace "`r?`n", ' ')"
    throw
}
