# Compiles and publishes the apps to a throwaway Business Central container, then runs the tests.
$ErrorActionPreference = 'Stop'

Install-Module BcContainerHelper -Force -AllowClobber -Scope CurrentUser
Import-Module BcContainerHelper

$password = ConvertTo-SecureString $env:BC_PASSWORD -AsPlainText -Force
$credential = New-Object pscredential $env:BC_USER, $password

$baseFolder = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$artifact = Get-BCArtifactUrl -type Sandbox -country w1 -version '28.5' -select Latest

$options = @{}
if ($env:WANT_SCREENSHOTS -eq 'true') {
    # The web client refused sign-in over plain HTTP, so serve it over HTTPS for screenshots.
    $options.NewBcContainer = {
        Param([Hashtable]$parameters)
        $parameters.useSSL = $true
        $parameters.installCertificateOnHost = $true
        New-BcContainer @parameters
        Invoke-ScriptInBcContainer $parameters.ContainerName -scriptblock { $progressPreference = 'SilentlyContinue' }
    }
}

try {
    Run-AlPipeline @options `
        -pipelineName 'gbclms' `
        -imageName '' `
        -baseFolder $baseFolder `
        -appFolders 'app' `
        -testFolders 'test' `
        -artifact $artifact `
        -credential $credential `
        -installTestRunner `
        -installTestFramework `
        -installTestLibraries `
        -keepContainer `
        -memoryLimit '8G' `
        -buildArtifactFolder (Join-Path $baseFolder '.output') `
        -testResultsFile (Join-Path $baseFolder 'TestResults.xml') `
        -gitHubActions
}
catch {
    Write-Host "::error title=Business Central pipeline::$($_.Exception.Message -replace "`r?`n", ' ')"
    throw
}
