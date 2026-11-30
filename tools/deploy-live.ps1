param([string]$SourceDirectory, [switch]$CheckOnly)
$ErrorActionPreference = 'Stop'
$account = 'd6245c9ec7e30ac1d307ab88b80230e8'
$project = 'the-genius-song'
$domain = 'thegeniussong-usa.cc'
$wrangler = 'C:\Ai Projects\AA\AA Codex\dashboard-worker\node_modules\wrangler\bin\wrangler.js'
$checker = Join-Path $PSScriptRoot 'check_release.py'
$savedEnvironment = @{}
$scopedNames = @('CLOUDFLARE_ACCOUNT_ID','CLOUDFLARE_API_TOKEN','CLOUDFLARE_API_KEY','CLOUDFLARE_EMAIL','CLOUDFLARE_API_BASE_URL','CI','WRANGLER_SEND_METRICS')
foreach ($name in $scopedNames) { $savedEnvironment[$name] = [Environment]::GetEnvironmentVariable($name, 'Process') }
$startLocation = Get-Location
function Git-Result([string[]]$Arguments) {
    $output = & git @Arguments
    if ($LASTEXITCODE -ne 0) { throw 'Git verification failed; no upload will run.' }
    return ($output | Out-String).Trim()
}
function Record-Release([string]$Outcome) {
    Set-Location -LiteralPath $source
    $localDate = [TimeZoneInfo]::ConvertTimeBySystemTimeZoneId([DateTime]::UtcNow, 'India Standard Time').ToString('yyyy-MM-dd HH:mm:ss')
    $entry = "`n## $localDate IST - Direct PC deployment`n- Pages project: $project; domain: $domain; production branch: $productionBranch.`n- Uploaded/attempted source revision: $revision.`n- Outcome: $Outcome`n- Retained local artifact: $artifact.`n"
    [IO.File]::AppendAllText((Join-Path $source 'CONTEXT.md'), $entry, (New-Object Text.UTF8Encoding($false)))
    $null = Git-Result @('add','--','CONTEXT.md')
    $null = Git-Result @('commit','-m','Record direct Pages deployment result [skip ci]')
    $null = Git-Result @('push','origin',"HEAD:refs/heads/$branch")
}
try {
    if (-not $SourceDirectory) {
        Write-Host 'Select the COMPLETE, corrected checkout of affiliate-auto/the-genius-song.'
        Write-Host 'Do not select the older DesignbyFahad checkout. This script does not apply SEO repairs.'
        $SourceDirectory = Read-Host 'Full path to the reconciled production checkout'
    }
    if (-not $SourceDirectory -or -not (Test-Path -LiteralPath $SourceDirectory -PathType Container)) { throw 'A real reconciled source folder is required.' }
    $source = (Resolve-Path -LiteralPath $SourceDirectory).Path
    Set-Location -LiteralPath $source
    $remote = Git-Result @('remote','get-url','origin')
    if ($remote -notmatch '^(https://github\.com/|git@github\.com:)affiliate-auto/the-genius-song(?:\.git)?$') { throw 'Wrong repository. Only affiliate-auto/the-genius-song is accepted. Nothing was deployed.' }
    $gitRoot = Git-Result @('rev-parse','--show-toplevel')
    if ([IO.Path]::GetFullPath($gitRoot).TrimEnd('\','/') -ne [IO.Path]::GetFullPath($source).TrimEnd('\','/')) { throw 'Select the repository root, not a subdirectory.' }
    $branch = Git-Result @('branch','--show-current')
    if (-not $branch -or $branch -eq 'main' -or $branch -eq 'master') { throw 'Use a committed feature branch; this script never pushes main.' }
    if (Git-Result @('status','--porcelain')) { throw 'Commit all source changes and update CONTEXT.md before deploying.' }
    if (-not (Test-Path -LiteralPath 'CONTEXT.md')) { throw 'The production source checkout needs an up-to-date committed CONTEXT.md.' }
    $revision = Git-Result @('rev-parse','HEAD')
    $remoteHead = Git-Result @('ls-remote','origin',"refs/heads/$branch")
    if (($remoteHead -split '\s+')[0] -ne $revision) { throw 'Back up this exact feature-branch commit to origin first. No upload was made.' }
    Write-Host 'Checking SEO and comparing source bodies with the live site...'
    & python -X utf8 $checker $source --live
    if ($LASTEXITCODE -ne 0) { throw 'Release preflight failed. Fix/reconcile the authoritative source first; nothing was uploaded.' }
    if ($CheckOnly) { Write-Host 'Source checks passed. CheckOnly: no credentials requested and no upload performed.'; return }
    if (-not (Test-Path -LiteralPath $wrangler -PathType Leaf)) { throw 'The local Wrangler installation was not found. No packages were installed.' }
    # Never use the shared login, inherited API key or another app's API-base override.
    foreach ($name in $scopedNames) { [Environment]::SetEnvironmentVariable($name, $null, 'Process') }
    $env:CLOUDFLARE_ACCOUNT_ID = $account
    $env:WRANGLER_SEND_METRICS = 'false'
    $env:CI = 'true'
    $privateToken = Read-Host 'Cloudflare token for this account (hidden; never paste it in chat)' -AsSecureString
    $tokenPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($privateToken)
    try { $env:CLOUDFLARE_API_TOKEN = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($tokenPointer) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($tokenPointer); $privateToken.Dispose() }
    if (-not $env:CLOUDFLARE_API_TOKEN) { throw 'No project token supplied; upload refused.' }
    $headers = @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" }
    try {
        $details = Invoke-RestMethod -Method Get -Uri "https://api.cloudflare.com/client/v4/accounts/$account/pages/projects/$project" -Headers $headers -MaximumRedirection 0 -TimeoutSec 30
    } catch { throw 'Cloudflare rejected the existing-project lookup. Check token access; no project was created or uploaded.' }
    if (-not $details.success -or $details.result.name -ne $project -or $domain -notin @($details.result.domains)) { throw 'Project/domain verification failed. Upload refused.' }
    $productionBranch = [string]$details.result.production_branch
    if (-not $productionBranch -or $productionBranch.StartsWith('-')) { throw 'Cloudflare did not return a valid production branch.' }
    if ($details.result.source.config.owner -ne 'affiliate-auto' -or $details.result.source.config.repo_name -ne 'the-genius-song') { throw 'Cloudflare project source does not match the expected repository.' }
    Write-Host "Verified existing Pages project: $project; domain: $domain; production branch: $productionBranch"
    # A tracked-file archive prevents ignored local keys/caches from being uploaded.
    $files = @(& git -c core.quotepath=false ls-files)
    if ($LASTEXITCODE -ne 0) { throw 'Cannot enumerate tracked release files.' }
    if ($files | Where-Object { $_ -match '(^|/)(\.env[^/]*|\.cloudflare[^/]*|[^/]*\.(pem|key)|wrangler\.(toml|json|jsonc))$' -or $_ -match '(^|/)\.\.' }) { throw 'Tracked credential/config paths require manual release review; upload refused.' }
    $publicFiles = @($files | Where-Object { $_ -notmatch '^(\.github/|tools/|tests/)' -and $_ -notmatch '\.(md|ps1|py)$' })
    $releaseParent = Join-Path ([IO.Path]::GetTempPath()) ('genius-release-' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $releaseParent | Out-Null
    $archive = Join-Path $releaseParent 'release.zip'
    $artifact = Join-Path $releaseParent 'site'
    & git archive --format=zip "--output=$archive" HEAD -- @publicFiles
    if ($LASTEXITCODE -ne 0) { throw 'Release archive failed.' }
    Expand-Archive -LiteralPath $archive -DestinationPath $artifact
    & python -X utf8 $checker $artifact --live
    if ($LASTEXITCODE -ne 0) { throw 'Archived artifact failed preflight; no upload performed.' }
    $confirm = Read-Host "Type DEPLOY $domain to publish this full artifact ($revision)"
    if ($confirm -cne "DEPLOY $domain") { throw 'Deployment cancelled before upload.' }
    Set-Location -LiteralPath $artifact
    Write-Host "Uploading complete tracked artifact from $artifact"
    try {
        & node $wrangler pages deploy $artifact --project-name $project --branch $productionBranch --commit-hash $revision --commit-dirty=false
        $uploadExit = $LASTEXITCODE
    } catch {
        Record-Release 'Upload process errored; deployment outcome UNKNOWN. Inspect Pages before retrying.'
        throw 'Upload process errored. Inspect Pages deployments before retrying; do not assume nothing changed.'
    }
    if ($uploadExit -ne 0) {
        Record-Release 'Wrangler returned a nonzero exit; deployment outcome UNKNOWN. Inspect Pages before retrying.'
        throw 'Wrangler did not confirm success. Inspect Pages deployments before retrying; do not assume nothing changed.'
    }
    Write-Host 'Wrangler reported success. Checking published HTML (no repeat upload on verification failure)...'
    & python -X utf8 $checker $source --verify-published
    $publishedVerified = $LASTEXITCODE -eq 0
    Record-Release "Wrangler reported success. Published metadata/body verification passed: $publishedVerified. A failed check does not undo the upload; inspect Pages before retrying."
    Write-Host 'Deployment result recorded in CONTEXT.md and backed up to the feature branch. Git main was not pushed.'
    Write-Host "Source revision: $revision; retained release artifact: $artifact"
    if (-not $publishedVerified) { throw 'Upload returned success but published HTML is not verified. Do not repeat the upload automatically.' }
} finally {
    foreach ($name in $scopedNames) { [Environment]::SetEnvironmentVariable($name, $savedEnvironment[$name], 'Process') }
    Set-Location -LiteralPath $startLocation
}
