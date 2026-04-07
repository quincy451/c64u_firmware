param(
    [string]$Repo = "c64-ultimate-legacy-firmware-3.14",
    [string]$Owner,
    [ValidateSet("private", "public")]
    [string]$Visibility = "private",
    [string]$Token = $(if ($env:GITHUB_TOKEN) { $env:GITHUB_TOKEN } elseif ($env:GH_TOKEN) { $env:GH_TOKEN } else { "" })
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if (-not $Token) {
    throw "Set GITHUB_TOKEN or GH_TOKEN, or pass -Token with a GitHub token that can create repos and push code."
}

$headers = @{
    Authorization          = "Bearer $Token"
    Accept                 = "application/vnd.github+json"
    "X-GitHub-Api-Version" = "2022-11-28"
    "User-Agent"           = "c64-ultimate-legacy-firmware-publisher"
}

function Invoke-GitHubJson {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Uri,
        [string]$Method = "GET",
        [object]$Body
    )

    $request = @{
        Uri     = $Uri
        Method  = $Method
        Headers = $headers
    }

    if ($null -ne $Body) {
        $request.Body = ($Body | ConvertTo-Json -Depth 5)
    }

    Invoke-RestMethod @request
}

function Test-RepoExists {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Uri
    )

    try {
        $null = Invoke-GitHubJson -Uri $Uri
        return $true
    } catch {
        $response = $_.Exception.Response
        if ($null -ne $response -and [int]$response.StatusCode -eq 404) {
            return $false
        }

        throw
    }
}

$authUser = Invoke-GitHubJson -Uri "https://api.github.com/user"
if (-not $Owner) {
    $Owner = $authUser.login
}

$description = "Legacy Commodore 64 Ultimate firmware package for version 3.14"
$repoApiUri = "https://api.github.com/repos/$Owner/$Repo"
$repoExists = Test-RepoExists -Uri $repoApiUri

if (-not $repoExists) {
    $body = @{
        name        = $Repo
        description = $description
        private     = ($Visibility -eq "private")
    }

    if ($Owner -eq $authUser.login) {
        $null = Invoke-GitHubJson -Uri "https://api.github.com/user/repos" -Method "POST" -Body $body
    } else {
        $null = Invoke-GitHubJson -Uri "https://api.github.com/orgs/$Owner/repos" -Method "POST" -Body $body
    }
}

$remoteUrl = "https://github.com/$Owner/$Repo.git"
$originUrl = git remote get-url origin 2>$null
if ($LASTEXITCODE -eq 0 -and $originUrl) {
    git remote set-url origin $remoteUrl
} else {
    git remote add origin $remoteUrl
}

$basicAuth = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("x-access-token:$Token"))
git -c "http.https://github.com/.extraheader=AUTHORIZATION: basic $basicAuth" push -u origin main

Write-Host "Published to https://github.com/$Owner/$Repo"
