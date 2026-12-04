# Compiles and publishes the apps to a throwaway Business Central container, then runs the tests.
$ErrorActionPreference = 'Stop'

Install-Module BcContainerHelper -Force -AllowClobber -Scope CurrentUser
Import-Module BcContainerHelper

$password = ConvertTo-SecureString $env:BC_PASSWORD -AsPlainText -Force
$credential = New-Object pscredential $env:BC_USER, $password

$baseFolder = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$artifact = Get-BCArtifactUrl -type Sandbox -country w1 -version '28.5' -select Latest

try {
    Run-AlPipeline `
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
