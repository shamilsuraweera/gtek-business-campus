# Compiles and publishes the apps to a throwaway Business Central container, then runs the tests.
$ErrorActionPreference = 'Stop'

Install-Module BcContainerHelper -Force -AllowClobber -Scope CurrentUser
Import-Module BcContainerHelper

# The container exists only for this job, so its password is random and never stored.
$password = ConvertTo-SecureString ("P!" + [guid]::NewGuid().ToString('N')) -AsPlainText -Force
$credential = New-Object pscredential 'admin', $password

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
        -memoryLimit '8G' `
        -buildArtifactFolder (Join-Path $baseFolder '.output') `
        -testResultsFile (Join-Path $baseFolder 'TestResults.xml') `
        -gitHubActions
}
catch {
    Write-Host "::error title=Business Central pipeline::$($_.Exception.Message -replace "`r?`n", ' ')"
    throw
}
