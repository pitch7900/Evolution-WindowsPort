<#
.SYNOPSIS
    Intègre les mises à jour de GNOME (Evolution, EDS, EWS) dans le monodépôt.

.DESCRIPTION
    Procédure documentée dans UPSTREAM.md. Le script ne fait QUE LIRE depuis GNOME
    (git fetch) : il n'envoie jamais rien vers GNOME ni vers GitHub.

    Pour chaque projet :
      1. fetch de l'amont dans le dépôt de suivi  <projet>\.git-upstream (lecture seule) ;
      2. copie de ce dépôt dans -WorkDir (l'original n'est pas modifié) ;
      3. commit « Sync » reprenant l'état réel du monodépôt (HEAD) dans la copie ;
      4. fusion de -Ref (par défaut origin/master) dans la copie ;
      5. avec -Apply : le résultat de la fusion est appliqué à l'index et à l'arbre de
         travail du monodépôt (à commiter ensuite à la main) ;
      6. avec -Promote : la branche windows-native du dépôt de suivi original est avancée
         sur le résultat, pour que la prochaine synchronisation parte de là.

    Sans -Apply, le script s'arrête après la fusion (essai à blanc, rien n'est modifié
    dans le monodépôt).

.PARAMETER Project
    all (défaut), evolution-data-server, evolution ou evolution-ews.

.PARAMETER Ref
    Référence amont à fusionner (défaut origin/master ; ex. 3.62.2 pour un tag).

.PARAMETER WorkDir
    Dossier des copies de travail (défaut %TEMP%\evo-upstream-sync).

.PARAMETER SkipFetch
    N'interroge pas GNOME (utilise les références déjà récupérées).

.PARAMETER Apply
    Applique le résultat de la fusion au monodépôt (le dépôt doit être propre).

.PARAMETER Promote
    Avance windows-native du dépôt de suivi original (après -Apply validé).
#>
[CmdletBinding()]
param(
    [ValidateSet('all', 'evolution-data-server', 'evolution', 'evolution-ews')]
    [string]$Project = 'all',
    [string]$Ref = 'origin/master',
    [string]$WorkDir = (Join-Path $env:TEMP 'evo-upstream-sync'),
    [switch]$SkipFetch,
    [switch]$Apply,
    [switch]$Promote
)

$ErrorActionPreference = 'Stop'
$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path

<#
.SYNOPSIS
    Exécute git et échoue si le code de retour n'est pas nul.
#>
function Invoke-Git {
    param([string[]]$GitArgs, [switch]$AllowFail, [switch]$Quiet)
    $out = & git @GitArgs 2>&1
    if ($LASTEXITCODE -ne 0 -and -not $AllowFail) {
        throw "git $($GitArgs -join ' ') a échoué (code $LASTEXITCODE) :`n$($out -join "`n")"
    }
    if (-not $Quiet) { $out | ForEach-Object { "$_" } }
    $script:GitExit = $LASTEXITCODE
}

<#
.SYNOPSIS
    Retourne la sortie texte d'une commande git (une chaîne par ligne).
#>
function Get-GitOutput {
    param([string[]]$GitArgs)
    $out = & git @GitArgs 2>$null
    if ($LASTEXITCODE -ne 0) { throw "git $($GitArgs -join ' ') a échoué (code $LASTEXITCODE)" }
    return @($out)
}

<#
.SYNOPSIS
    Retourne la première ligne de la sortie d'une commande git (une valeur, ex. un hash).
#>
function Get-GitValue {
    param([string[]]$GitArgs)
    $lines = @(Get-GitOutput $GitArgs)
    return [string]$lines[0]
}

<#
.SYNOPSIS
    Synchronise un projet : copie, commit Sync, fusion, puis éventuellement application.
.OUTPUTS
    Objet résumé (projet, anciens/nouveaux hashes, état).
#>
function Sync-Project {
    param([string]$Name)

    $upstream = Join-Path $Root "$Name\.git-upstream"
    if (-not (Test-Path $upstream)) { throw "Dépôt de suivi introuvable : $upstream" }
    Write-Host ''
    Write-Host "=== $Name" -ForegroundColor Cyan

    # 1. Lecture seule depuis GNOME (le dépôt de suivi original n'est que mis à jour en lecture)
    if (-not $SkipFetch) {
        Write-Host 'fetch depuis GNOME (lecture seule)...'
        Invoke-Git @("--git-dir=$upstream", 'fetch', 'origin', '--tags', '--quiet')
    }
    $target = (Get-GitValue @("--git-dir=$upstream", 'rev-parse', "$Ref^{commit}"))

    # 2. Copie de travail : l'original n'est jamais modifié
    $copy = Join-Path $WorkDir "$Name.git"
    $wt = Join-Path $WorkDir "$Name-wt"
    if (Test-Path $WorkDir) {
        foreach ($p in @($copy, $wt)) { if (Test-Path $p) { Remove-Item $p -Recurse -Force } }
    }
    New-Item -ItemType Directory -Force $wt | Out-Null
    Copy-Item $upstream $copy -Recurse -Force
    $g = @("--git-dir=$copy", "--work-tree=$wt")
    # Aucun envoi possible depuis la copie
    Invoke-Git @("--git-dir=$copy", 'remote', 'set-url', '--push', 'origin', 'no_push') -Quiet
    # Le monodépôt est en CRLF (autocrlf=true), les dépôts amont en LF : normaliser en entrée
    Invoke-Git ($g + @('config', 'core.autocrlf', 'input')) -Quiet
    Invoke-Git ($g + @('config', 'core.safecrlf', 'false')) -Quiet
    Invoke-Git ($g + @('config', 'user.name', (Get-GitValue @('config', 'user.name')))) -Quiet
    Invoke-Git ($g + @('config', 'user.email', (Get-GitValue @('config', 'user.email')))) -Quiet

    # 3. Commit « Sync » : état réel du monodépôt (HEAD) par-dessus windows-native
    Invoke-Git ($g + @('checkout', '--quiet', '-f', '-b', 'sync-test', 'windows-native')) -Quiet
    Get-ChildItem $wt -Force | Where-Object { $_.Name -ne '.git' } | Remove-Item -Recurse -Force
    $tar = Join-Path $WorkDir "$Name.tar"
    Invoke-Git @('-C', $Root, 'archive', '--format=tar', '-o', $tar, 'HEAD', $Name) -Quiet
    & tar -xf $tar -C $wt --strip-components=1
    if ($LASTEXITCODE -ne 0) { throw "Extraction de l'état du monodépôt impossible ($Name)." }
    Remove-Item $tar -Force
    Invoke-Git ($g + @('add', '-A')) -Quiet
    Invoke-Git ($g + @('commit', '--quiet', '--allow-empty', '-m', 'Sync : etat du monodepot')) -Quiet
    $syncCommit = (Get-GitValue ($g + @('rev-parse', 'HEAD')))
    $oldBase = (Get-GitValue ($g + @('merge-base', $syncCommit, $target)))
    $ahead = (Get-GitValue ($g + @('rev-list', '--count', "$oldBase..$target")))
    Write-Host "base amont actuelle : $($oldBase.Substring(0,10))   cible : $($target.Substring(0,10))   ($ahead commits à intégrer)"

    # 4. Fusion
    Invoke-Git ($g + @('merge', '--no-edit', '-m', "Fusion upstream $Ref dans le port Windows", $target)) -AllowFail -Quiet
    $conflicts = @(Get-GitOutput ($g + @('diff', '--name-only', '--diff-filter=U')))
    if ($conflicts.Count -gt 0) {
        Write-Host "CONFLITS ($($conflicts.Count)) :" -ForegroundColor Red
        $conflicts | ForEach-Object { Write-Host "  $_" }
        Write-Host "À résoudre dans $wt (git --git-dir=$copy --work-tree=$wt ...), puis terminer la fusion (commit) et relancer avec -SkipFetch -Apply." -ForegroundColor Yellow
        return [pscustomobject]@{ Projet = $Name; Etat = 'CONFLITS'; Base = $oldBase; Cible = $target; Fichiers = $conflicts.Count }
    }
    $head = (Get-GitValue ($g + @('rev-parse', 'HEAD')))
    $files = @(Get-GitOutput ($g + @('diff', '--name-only', $syncCommit, $head)))
    Write-Host "fusion sans conflit : $($files.Count) fichiers modifiés par l'amont" -ForegroundColor Green

    $state = 'FUSION OK (essai à blanc)'
    if ($Apply -and $files.Count -gt 0) {
        # 5. Application au monodépôt : index puis arbre de travail
        $dirty = @(Get-GitOutput @('-C', $Root, 'status', '--porcelain', '--', $Name))
        if ($dirty.Count -gt 0) { throw "Le dossier $Name contient des modifications non commitées : commitez-les d'abord." }
        $patch = Join-Path $WorkDir "$Name.patch"
        Invoke-Git ($g + @('diff', '--binary', "$syncCommit", $head, '--output', $patch)) -Quiet
        Invoke-Git @('-C', $Root, 'apply', '--cached', '--binary', "--directory=$Name", $patch)
        foreach ($f in $files) {
            Invoke-Git @('-C', $Root, 'checkout', '--', "$Name/$f") -AllowFail -Quiet
        }
        $state = 'APPLIQUÉ (à commiter)'
    }
    elseif ($Apply) { $state = 'DÉJÀ À JOUR' }

    # 6. Promotion : le dépôt de suivi original suit désormais le résultat
    if ($Promote) {
        Invoke-Git @("--git-dir=$upstream", 'fetch', '--quiet', $copy, 'sync-test')
        Invoke-Git @("--git-dir=$upstream", 'update-ref', 'refs/heads/windows-native', $head)
        Write-Host "windows-native du dépôt de suivi avancé sur $($head.Substring(0,10))"
        $state += ' + PROMU'
    }
    return [pscustomobject]@{ Projet = $Name; Etat = $state; Base = $oldBase; Cible = $target; Fichiers = $files.Count }
}

# EDS d'abord, puis EWS (dépend d'EDS), puis Evolution
$order = 'evolution-data-server', 'evolution-ews', 'evolution'
if ($Project -ne 'all') { $order = @($Project) }

Write-Host 'Aucun envoi vers GNOME ni GitHub : lecture seule depuis l''amont.' -ForegroundColor DarkGray
$results = foreach ($p in $order) { Sync-Project -Name $p }

Write-Host ''
Write-Host '=== Résumé' -ForegroundColor Cyan
$results | ForEach-Object {
    '{0,-24} {1,-28} {2} -> {3}  ({4} fichiers)' -f $_.Projet, $_.Etat, $_.Base.Substring(0, 10), $_.Cible.Substring(0, 10), $_.Fichiers
}
if ($results | Where-Object { $_.Etat -like 'CONFLITS*' }) { exit 2 }
if ($Apply) {
    Write-Host ''
    Write-Host 'Étapes suivantes : tools\build-eds.bat (dans une copie du préfixe, voir UPSTREAM.md), run-tests.bat, vérification manuelle,' -ForegroundColor Yellow
    Write-Host 'régénération du patch EDS, mise à jour de UPSTREAM.md / CHANGELOG.md, puis commit.' -ForegroundColor Yellow
}
