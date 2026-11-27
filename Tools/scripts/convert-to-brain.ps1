[CmdletBinding()]
param(
    [switch]$DryRun,
    [switch]$MigrateDotNames,
    [switch]$MigrateTaxonomy,
    [string]$Source = "inbox\internal\processed",
    [string]$Vault = "brain",
    [string[]]$WorkspaceRoots = @()
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$repoRoot = git rev-parse --show-toplevel 2>$null
if (-not $repoRoot) { throw "run from within the repository" }
$sourceDir = if ([IO.Path]::IsPathRooted($Source)) { $Source } else { Join-Path $repoRoot $Source }
$vaultDir = if ([IO.Path]::IsPathRooted($Vault)) { $Vault } else { Join-Path $repoRoot $Vault }
$roots = if ($WorkspaceRoots.Count) { $WorkspaceRoots } else { @((Join-Path $HOME "source\projects"), (Join-Path $HOME "source\repos")) }

if (-not (Test-Path -LiteralPath $sourceDir)) { throw "source directory not found: $sourceDir" }

# Dot-name normalization (cs012): a workspace/project name with a leading dot
# strips it at the mechanism boundary - note names, links, and properties carry
# the dot-stripped form; disk paths and remote URLs keep their true dotted form.
function Get-NormalizedName {
    param([string]$Name)
    if ($Name -match "\A\.(.+)\z") { return $Matches[1] }
    return $Name
}

function Repair-FrontmatterProperty {
    param([string]$Text, [string]$PropertyName, [string]$OldValue, [string]$NewValue)
    $m = [regex]::Match($Text, "(?s)\A---\r?\n(.*?)\r?\n---\r?\n(.*)\z")
    if (-not $m.Success) { return $Text }
    $lines = $m.Groups[1].Value -split "\r?\n"
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match "\A$([regex]::Escape($PropertyName)): ") {
            $val = $lines[$i].Substring($PropertyName.Length + 2).Trim()
            if ($val -eq $OldValue) { $lines[$i] = "$PropertyName`: $NewValue" }
        }
    }
    return "---`n" + ($lines -join "`n") + "`n---`n" + $m.Groups[2].Value
}

if ($MigrateDotNames) {
    $dotNames = [System.Collections.Generic.HashSet[string]]::new()
    if (Test-Path -LiteralPath $vaultDir) {
        foreach ($f in (Get-ChildItem -LiteralPath $vaultDir -Filter "*.md")) {
            if ($f.Name -match "\A\..+\.md\z") { [void]$dotNames.Add($f.BaseName) }
            if ($f.BaseName -match "\Arepo-\.(.+)\z") { [void]$dotNames.Add($Matches[1]) }
            $text = Get-Content -LiteralPath $f.FullName -Raw
            foreach ($m in [regex]::Matches($text, '(?m)^workspace: "\[\[\.([^\]]+)\]\]"')) {
                [void]$dotNames.Add($m.Groups[1].Value)
            }
        }
    }
    if ($dotNames.Count -eq 0) { Write-Output "dot-name migration: nothing to migrate" }
    foreach ($dot in ($dotNames | Sort-Object)) {
        $norm = Get-NormalizedName $dot
        if ($norm -eq $dot) { continue }
        $dotWsPath = Join-Path $vaultDir "$dot.md"
        $dotRepoPath = Join-Path $vaultDir "repo-$dot.md"
        $normRepoPath = Join-Path $vaultDir "repo-$norm.md"
        if ($DryRun) {
            $relinkCount = 0
            if (Test-Path -LiteralPath $vaultDir) {
                foreach ($f in (Get-ChildItem -LiteralPath $vaultDir -Filter "*.md")) {
                    $t = Get-Content -LiteralPath $f.FullName -Raw
                    if ($t -match "(?m)^workspace: `"\[\[$([regex]::Escape($dot))\]\]`"") { $relinkCount++ }
                }
            }
            $repoAct = "absent"
            if ((Test-Path -LiteralPath $dotRepoPath) -and (Test-Path -LiteralPath $normRepoPath)) { $repoAct = "merge into repo-$norm.md" }
            elseif (Test-Path -LiteralPath $dotRepoPath) { $repoAct = "rename to repo-$norm.md" }
            Write-Output "  would migrate: $dot -> $norm (relink $relinkCount record(s); repo note: $repoAct; retire $dot.md)"
            continue
        }
        foreach ($f in (Get-ChildItem -LiteralPath $vaultDir -Filter "*.md")) {
            $text = Get-Content -LiteralPath $f.FullName -Raw
            $new = Repair-FrontmatterProperty $text "workspace" ('"[[' + $dot + ']]"') ('"[[' + $norm + ']]"')
            $new = Repair-FrontmatterProperty $new "project" $dot $norm
            if ($new -ne $text) { Set-Content -LiteralPath $f.FullName -Value $new -NoNewline -Encoding utf8 }
        }
        if (Test-Path -LiteralPath $dotRepoPath) {
            if (Test-Path -LiteralPath $normRepoPath) {
                $srcText = Get-Content -LiteralPath $dotRepoPath -Raw
                $dstText = Get-Content -LiteralPath $normRepoPath -Raw
                $curated = @()
                if ($srcText -match "(?m)^- Key docs: (.+)$") {
                    if ($Matches[1].Trim() -ne "none recorded.") { $curated += "- Key docs: $($Matches[1].Trim())" }
                }
                if ($srcText -match "(?s)## Relationships\r?\n(.*)\z") {
                    foreach ($line in ($Matches[1] -split "\r?\n")) {
                        $t = $line.Trim()
                        if (-not $t) { continue }
                        if ($t -match "^- (Realizes|Serves|Built on)[^:]*: none recorded\.?$") { continue }
                        if ($t.StartsWith("- ")) { $curated += $t } else { $curated += "- $t" }
                    }
                }
                if ($curated.Count) {
                    $dstLines = $dstText -split "\r?\n"
                    foreach ($c in $curated) {
                        $slot = [regex]::Escape(($c -replace "\A- ([^:]+):.*\z", '$1'))
                        $idx2 = 0
                        for ($i = 0; $i -lt $dstLines.Count; $i++) {
                            if ($dstLines[$i] -match "\A- ${slot}: ") { $idx2 = $i; break }
                        }
                        if ($idx2 -gt 0) { $dstLines[$idx2] = $c }
                        else { $dstLines += $c }
                    }
                    Set-Content -LiteralPath $normRepoPath -Value (($dstLines -join "`n") + "`n") -NoNewline -Encoding utf8
                }
                Remove-Item -LiteralPath $dotRepoPath
            } else {
                Move-Item -LiteralPath $dotRepoPath -Destination $normRepoPath
            }
        }
        if (Test-Path -LiteralPath $dotWsPath) { Remove-Item -LiteralPath $dotWsPath }
        Write-Output "  migrated: $dot -> $norm"
    }
    if (-not $DryRun) { Write-Output "dot-name migration: complete" }
}

function Split-Frontmatter {
    param([string]$Text)
    if ($Text -match "(?s)\A---\r?\n(.*?)\r?\n---\r?\n(.*)\z") {
        $front = $Matches[1]
        $body = $Matches[2]
        $props = @{}
        foreach ($line in ($front -split "\r?\n")) {
            if ($line -match "\A([A-Za-z0-9_-]+):\s*(.*)\z") { $props[$Matches[1].ToLower()] = $Matches[2].Trim() }
        }
        [pscustomobject]@{ Props = $props; Body = $body }
    } else {
        [pscustomobject]@{ Props = @{}; Body = $Text }
    }
}

function Get-Tags {
    param([string]$Text)
    $tags = @()
    $inTags = $false
    foreach ($line in ($Text -split "\r?\n")) {
        if ($line -match "^tags:\s*$") { $inTags = $true; continue }
        if ($inTags) {
            if ($line -match "^\s+-\s*(.+?)\s*$") { $tags += $Matches[1] }
            else { $inTags = $false }
        }
    }
    return $tags
}

function Get-BoardKeys {
    param([string]$Text)
    return @([regex]::Matches($Text, '\bT-\d{3,}\b') | ForEach-Object { $_.Value } | Sort-Object -Unique)
}

function Get-NoteTitle {
    param([string]$Text)
    if ($Text -match "(?m)^# (.+)$") { return $Matches[1].Trim() }
    return ""
}

function Get-FrontmatterListBlock {
    param([string]$Text, [string]$PropertyName)
    $m = [regex]::Match($Text, "(?s)\A---\r?\n(.*?)\r?\n---\r?\n")
    if (-not $m.Success) { return @() }
    $items = @(); $inBlock = $false
    foreach ($line in ($m.Groups[1].Value -split "\r?\n")) {
        if ($line -match "^$([regex]::Escape($PropertyName)):\s*$") { $inBlock = $true; continue }
        if ($inBlock) {
            if ($line -match "^\s+-\s*(.+?)\s*$") { $items += $Matches[1] }
            else { $inBlock = $false }
        }
    }
    return $items
}

$reports = @(Get-ChildItem -LiteralPath $sourceDir -Filter *.md | Sort-Object Name)
if ($reports.Count -eq 0 -and -not $MigrateDotNames -and -not $MigrateTaxonomy) { Write-Output "no reports to convert"; exit 0 }

$parsed = foreach ($r in $reports) {
    $text = Get-Content -LiteralPath $r.FullName -Raw
    $split = Split-Frontmatter $text
    $explicit = ""
    if ($split.Props.ContainsKey("project") -and $split.Props["project"]) {
        $explicit = Get-NormalizedName $split.Props["project"]
        $split.Props["project"] = $explicit
    }
    $kind = ""
    if ($split.Props.ContainsKey("kind") -and $split.Props["kind"]) { $kind = $split.Props["kind"].Trim().ToLowerInvariant() }
    [pscustomobject]@{
        File = $r.Name
        Props = $split.Props
        Body = $split.Body
        Raw = $text
        Kind = $kind
        ExplicitProject = $explicit
        Project = ""
        TargetExists = (Test-Path -LiteralPath (Join-Path $vaultDir $r.Name))
    }
}

# Routing (cs010/cs013): the post's kind: frontmatter is the router of record.
# analysis-report takes the artifact-note path; artifact takes the transport
# path (seam + reference note); everything else - including kind-less posts,
# the grandfathered default - converts as a session record.
$sessionItems = @($parsed | Where-Object { $_.Kind -ne "analysis-report" -and $_.Kind -ne "artifact" })
$artifactItems = @($parsed | Where-Object { $_.Kind -eq "analysis-report" })
$seamItems = @($parsed | Where-Object { $_.Kind -eq "artifact" })

$knownProjects = @($sessionItems | Where-Object { $_.ExplicitProject } | ForEach-Object { $_.ExplicitProject } | Select-Object -Unique | Sort-Object { $_.Length } -Descending)
foreach ($item in $sessionItems) {
    if ($item.ExplicitProject) { $item.Project = $item.ExplicitProject }
    else {
        $slug = $item.File -replace "\Ainternal-\d{8}T\d{6}Z-", ""
        $slug = $slug -replace "\.md\z", ""
        $slug = Get-NormalizedName $slug
        $match = $knownProjects | Where-Object { $slug -eq $_ -or $slug.StartsWith("$_-") } | Select-Object -First 1
        $item.Project = if ($match) { $match } else { "unknown" }
    }
}
foreach ($item in $artifactItems) {
    if ($item.ExplicitProject) { $item.Project = $item.ExplicitProject }
    else {
        $slug = $item.File -replace "\Aanalysis-\d{8}T\d{6}Z-", ""
        $slug = $slug -replace "\.md\z", ""
        $slug = Get-NormalizedName $slug
        $match = $knownProjects | Where-Object { $slug -eq $_ -or $slug.StartsWith("$_-") } | Select-Object -First 1
        $item.Project = if ($match) { $match } else { "unknown" }
    }
}
foreach ($item in $seamItems) {
    if ($item.ExplicitProject) { $item.Project = $item.ExplicitProject }
    else {
        $slug = $item.File -replace "\Aartifact-\d{8}T\d{6}Z-", ""
        $slug = $slug -replace "\.md\z", ""
        $slug = Get-NormalizedName $slug
        $match = $knownProjects | Where-Object { $slug -eq $_ -or $slug.StartsWith("$_-") } | Select-Object -First 1
        $item.Project = if ($match) { $match } else { "unknown" }
    }
}

$workspaces = @{}
foreach ($name in ($sessionItems | Group-Object -Property Project | Select-Object -ExpandProperty Name)) {
    # The reserved binding name (cs010): a locationless workspace binds by
    # question, not by path - the probe is skipped for it regardless of what
    # folders exist, and the kind is set by the binding, not a path test.
    $isLocationless = ($name -eq "locationless")
    $wsPath = ""
    if (-not $isLocationless) {
    foreach ($root in $roots) {
        $candidate = Join-Path $root $name
        if (Test-Path -LiteralPath $candidate) { $wsPath = $candidate; break }
        $dotted = Join-Path $root ".$name"
        if (Test-Path -LiteralPath $dotted) { $wsPath = $dotted; break }
    }
    }
    $pathExists = [bool]$wsPath
    $isRepo = $pathExists -and (Test-Path -LiteralPath (Join-Path $wsPath ".git"))
    $remote = ""
    if ($isRepo) {
        $remote = git -C $wsPath remote get-url origin 2>$null
        if ($LASTEXITCODE -ne 0 -or -not $remote) { $remote = "" }
    }
    $records = @($sessionItems | Where-Object { $_.Project -eq $name })
    $captures = @($records | ForEach-Object { if ($_.Props.ContainsKey("captured") -and $_.Props["captured"]) { $_.Props["captured"] } })
    $first = $captures | Sort-Object | Select-Object -First 1
    $last = $captures | Sort-Object -Descending | Select-Object -First 1
    $workspaces[$name] = [pscustomobject]@{
        Name = $name
        Kind = $(if ($isLocationless) { "locationless" } elseif ($isRepo) { "repo" } else { "folder" })
        Path = $(if ($pathExists) { $wsPath } else { "" })
        IsRepo = $isRepo
        Remote = $remote
        First = $first
        Last = $last
        SourceCount = $records.Count
        NoteExists = (Test-Path -LiteralPath (Join-Path $vaultDir "$name.md"))
    }
}

$sourceRel = ($Source -replace "\\", "/")

$boardKeysByProject = @{}
foreach ($item in $sessionItems) {
    $k = @(Get-BoardKeys $item.Body)
    if ($k.Count) {
        if (-not $boardKeysByProject.ContainsKey($item.Project)) { $boardKeysByProject[$item.Project] = [System.Collections.Generic.HashSet[string]]::new() }
        foreach ($x in $k) { $boardKeysByProject[$item.Project].Add($x) | Out-Null }
    }
}

function New-SessionNote {
    param($Item)
    $p = $Item.Props
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("---")
    $lines.Add("tags:")
    $lines.Add("  - session-record")
    foreach ($key in @("project", "session", "captured", "agent")) {
        if ($p.ContainsKey($key) -and $p[$key]) { $lines.Add("${key}: $($p[$key])") }
    }
    $keys = @(Get-BoardKeys $Item.Body)
    if ($keys.Count) {
        $lines.Add("board-keys:")
        foreach ($k in $keys) { $lines.Add("  - $k") }
    }
    $lines.Add("source: $sourceRel/$($Item.File)")
    $lines.Add('workspace: "[[' + $Item.Project + ']]"')
    $lines.Add("---")
    $lines.Add("")
    $lines.Add($Item.Body.TrimEnd())
    return (($lines -join "`n") + "`n")
}

function Get-VaultSessionMap {
    $map = @{}
    if (-not (Test-Path -LiteralPath $vaultDir)) { return $map }
    foreach ($f in (Get-ChildItem -LiteralPath $vaultDir -Filter *.md)) {
        $text = Get-Content -LiteralPath $f.FullName -Raw
        if ((Get-Tags $text) -notcontains "session-record") { continue }
        $split = Split-Frontmatter $text
        if ($split.Props.ContainsKey("session") -and $split.Props["session"]) {
            $sid = $split.Props["session"]
            if (-not $map.ContainsKey($sid)) { $map[$sid] = $f.BaseName }
        }
    }
    return $map
}

function New-ArtifactNote {
    param($Item, $SessionLink)
    # Authored-once (cs010): the artifact post is the authored artifact; the
    # note is written once and never rewritten by the mechanism. A missing
    # value is omitted, never invented.
    $p = $Item.Props
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("---")
    $lines.Add("tags:")
    $lines.Add("  - analysis-report")
    if ($p.ContainsKey("question") -and $p["question"]) { $lines.Add("question: $($p["question"])") }
    $lines.Add('workspace: "[[' + $Item.Project + ']]"')
    if ($SessionLink) { $lines.Add('session: "[[' + $SessionLink + ']]"') }
    $arts = @(Get-FrontmatterListBlock $Item.Raw "artifacts")
    if ($arts.Count) {
        $lines.Add("artifacts:")
        foreach ($a in $arts) { $lines.Add("  - $a") }
    }
    if ($p.ContainsKey("captured") -and $p["captured"]) { $lines.Add("captured: $($p["captured"])") }
    if ($p.ContainsKey("agent") -and $p["agent"]) { $lines.Add("agent: $($p["agent"])") }
    $keys = @(Get-BoardKeys $Item.Body)
    if ($keys.Count) {
        $lines.Add("board-keys:")
        foreach ($k in $keys) { $lines.Add("  - $k") }
    }
    $lines.Add("source: $sourceRel/$($Item.File)")
    $lines.Add("---")
    $lines.Add("")
    $lines.Add($Item.Body.TrimEnd())
    return (($lines -join "`n") + "`n")
}

function Get-ReferenceNoteName {
    param($Item)
    $name = $Item.File -replace "\Aartifact-\d{8}T\d{6}Z-", ""
    $name = $name -replace "\.md\z", ""
    $proj = if ($Item.ExplicitProject) { $Item.ExplicitProject } else { $Item.Project }
    if ($proj -and $proj -ne "unknown" -and $name -match "\A$([regex]::Escape($proj))-(.+)\z") { $name = $Matches[1] }
    return $name
}

function Get-ClaimedReferenceSlugs {
    # cs014: the set-membership scan - the reference-note slugs claimed by
    # an analysis report's artifacts: list, from this run's analysis posts
    # and the vault's existing analysis-report notes.
    $claimed = [System.Collections.Generic.HashSet[string]]::new()
    foreach ($item in $artifactItems) {
        foreach ($a in (Get-FrontmatterListBlock $item.Raw "artifacts")) {
            if ($a -match '\[\[([^\]|]+)(\|[^\]]*)?\]\]') { [void]$claimed.Add($Matches[1].Trim()) }
        }
    }
    if (Test-Path -LiteralPath $vaultDir) {
        foreach ($f in (Get-ChildItem -LiteralPath $vaultDir -Filter *.md)) {
            $text = Get-Content -LiteralPath $f.FullName -Raw
            if ((Get-Tags $text) -notcontains "analysis-report") { continue }
            foreach ($a in (Get-FrontmatterListBlock $text "artifacts")) {
                if ($a -match '\[\[([^\]|]+)(\|[^\]]*)?\]\]') { [void]$claimed.Add($Matches[1].Trim()) }
            }
        }
    }
    # The comma wraps the set so an empty one survives the pipeline
    # (an empty collection unwinds to nothing, and the caller would see null).
    return ,$claimed
}

function New-ReferenceNote {
    param($Item, $SessionLink, $IsSetMember)
    # The reference note (cs013; link configuration cs014): the knowledge
    # record for one preserved artifact. Always linked to the session that
    # created it (the resolved id; omitted when unresolvable, never
    # invented). One contextual anchor: a set member anchors exclusively
    # via its analysis report (no workspace); a standalone matches the
    # analysis-report shape (workspace + session). Authored-once - written
    # once, never rewritten by the mechanism. A missing value is omitted,
    # never invented.
    $p = $Item.Props
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("---")
    $lines.Add("tags:")
    $lines.Add("  - artifact-summary")
    if (-not $IsSetMember) { $lines.Add('workspace: "[[' + $Item.Project + ']]"') }
    if ($SessionLink) { $lines.Add('session: "[[' + $SessionLink + ']]"') }
    $seamBase = $Item.File -replace "\.md\z", ""
    $lines.Add('artifact: "[[' + $seamBase + ']]"')
    $src = if ($p.ContainsKey("source") -and $p["source"]) { $p["source"] } else { "$sourceRel/$($Item.File)" }
    $lines.Add("source: $src")
    if ($p.ContainsKey("captured") -and $p["captured"]) { $lines.Add("captured: $($p["captured"])") }
    $lines.Add("---")
    $lines.Add("")
    if ($p.ContainsKey("title") -and $p["title"]) { $lines.Add("# $($p["title"])"); $lines.Add("") }
    if ($p.ContainsKey("summary") -and $p["summary"]) { $lines.Add($p["summary"]) }
    return (($lines -join "`n") + "`n")
}

function New-WorkspaceNote {
    param($Ws, $SessionCount, $Recent)
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("---")
    $lines.Add("tags:")
    $lines.Add("  - workspace")
    if ($Ws.First) { $lines.Add("first-captured: $($Ws.First)") }
    $lines.Add("kind: $($Ws.Kind)")
    if ($Ws.Last) { $lines.Add("last-used: $($Ws.Last)") }
    if ($Ws.Path) { $lines.Add("path: $($Ws.Path)") }
    if ($Ws.Remote) { $lines.Add('repo: "[[repo-' + $Ws.Name + ']]"') }
    $lines.Add("sessions: $SessionCount")
    $lines.Add("---")
    $lines.Add("")
    $lines.Add("# $($Ws.Name)")
    $lines.Add("")
    $lines.Add("## Operational")
    $lines.Add("")
    if ($Ws.Kind -eq "locationless") {
        $lines.Add("- Binding: by question - no location.")
    }
    elseif ($Ws.Path) { $lines.Add("- Path: $($Ws.Path)") } else { $lines.Add("- Path: not present on this machine") }
    $lines.Add("- Launch history: first captured $($Ws.First), last used $($Ws.Last), $SessionCount session record(s).")
    if ($Recent.Count) {
        $lines.Add("")
        $lines.Add("## Recent sessions")
        $lines.Add("")
        foreach ($r in $Recent) { $lines.Add("- [[$($r.Base)|$($r.Title)]]") }
    }
    return (($lines -join "`n") + "`n")
}

function Update-WorkspaceComputed {
    param($Ws, $ExistingText, $SessionCount, $Recent)
    $split = Split-Frontmatter $ExistingText
    $props = $split.Props
    foreach ($retired in @("tags", "remote", "board-keys", "key-docs")) {
        if ($props.ContainsKey($retired)) { $props.Remove($retired) }
    }
    if ($Ws.Last) { $props["last-used"] = $Ws.Last }
    $props["sessions"] = $SessionCount
    if ($Ws.Kind) { $props["kind"] = $Ws.Kind }
    if ($Ws.Path) { $props["path"] = $Ws.Path }
    elseif ($props.ContainsKey("path")) { $props.Remove("path") }
    if ($Ws.Remote) { $props["repo"] = "[[repo-$($Ws.Name)]]" }
    elseif ($props.ContainsKey("repo")) { $props.Remove("repo") }
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("---")
    $lines.Add("tags:")
    $lines.Add("  - workspace")
    foreach ($key in ($props.Keys | Sort-Object)) {
        $value = [string]$props[$key]
        $bare = $value
        if ($value -match '\A"(.*)"\z') { $bare = $Matches[1] }
        if ($bare -match '\A\[\[.+\]\]\z') { $lines.Add("${key}: `"$bare`"") } else { $lines.Add("${key}: $value") }
    }
    $lines.Add("---")
    $lines.Add("")
    $body = $split.Body -replace "\A(\r?\n)+", ""
    $newLine = "- Launch history: first captured $($Ws.First), last used $($Ws.Last), $SessionCount session record(s)."
    $body = $body -replace "(?m)^- Launch history: .*$", $newLine
    if ($Ws.Kind -eq "locationless") {
        $body = $body -replace "(?m)^- (Path|Binding): .*$", "- Binding: by question - no location."
        if (-not ($body -match "(?m)^- Binding: by question")) {
            $body = $body.TrimEnd() + "`n- Binding: by question - no location."
        }
    }
    elseif ($Ws.Path) { $body = $body -replace "(?m)^- Path: .*$", "- Path: $($Ws.Path)" }
    if ($Recent.Count) {
        $recentBlock = (@("## Recent sessions", "") + @($Recent | ForEach-Object { "- [[$($_.Base)|$($_.Title)]]" })) -join "`n"
        $idx = $body.IndexOf("## Recent sessions")
        if ($idx -ge 0) {
            $body = $body.Substring(0, $idx) + $recentBlock
        } else {
            $body = $body.TrimEnd() + "`n`n" + $recentBlock
        }
    }
    $lines.Add($body.TrimEnd())
    return (($lines -join "`n") + "`n")
}

function New-RepoNote {
    param($Ws, $BoardKeys)
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("---")
    $lines.Add("tags:")
    $lines.Add("  - ea-entity/repo")
    if ($BoardKeys -and $BoardKeys.Count) {
        $lines.Add("board-keys:")
        foreach ($k in $BoardKeys) { $lines.Add("  - $k") }
    }
    $lines.Add("remote: $($Ws.Remote)")
    $lines.Add("---")
    $lines.Add("")
    $lines.Add("# $($Ws.Name)")
    $lines.Add("")
    $lines.Add("## Characteristics")
    $lines.Add("")
    $lines.Add("- Remote: $($Ws.Remote)")
    $keysLine = if ($BoardKeys -and $BoardKeys.Count) { $BoardKeys -join ", " } else { "none recorded" }
    $lines.Add("- Board keys: $keysLine")
    $lines.Add("- Key docs: none recorded.")
    $lines.Add("")
    $lines.Add("## Relationships")
    $lines.Add("")
    $lines.Add("- Realizes (Application/Component): none recorded.")
    $lines.Add("- Serves (Domain): none recorded.")
    $lines.Add("- Built on (Software): none recorded.")
    return (($lines -join "`n") + "`n")
}

function Update-RepoComputed {
    param($Ws, $ExistingText, $BoardKeys)
    $split = Split-Frontmatter $ExistingText
    $preserved = @()
    if ($split.Body -match "(?s)## Relationships\r?\n(.*)\z") {
        foreach ($line in ($Matches[1] -split "\r?\n")) {
            $t = $line.Trim()
            if (-not $t) { continue }
            if ($t -match "^- (Realizes|Serves|Built on)[^:]*: none recorded\.?$") { continue }
            if ($t.StartsWith("- ")) { $preserved += $t } else { $preserved += "- $t" }
        }
    }
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add("---")
    $lines.Add("tags:")
    $lines.Add("  - ea-entity/repo")
    if ($BoardKeys -and $BoardKeys.Count) {
        $lines.Add("board-keys:")
        foreach ($k in $BoardKeys) { $lines.Add("  - $k") }
    }
    if ($Ws.Remote) { $lines.Add("remote: $($Ws.Remote)") }
    $lines.Add("---")
    $lines.Add("")
    $lines.Add("# $($Ws.Name)")
    $lines.Add("")
    $lines.Add("## Characteristics")
    $lines.Add("")
    $lines.Add("- Remote: $($Ws.Remote)")
    $keysLine = if ($BoardKeys -and $BoardKeys.Count) { $BoardKeys -join ", " } else { "none recorded" }
    $lines.Add("- Board keys: $keysLine")
    if ($split.Body -match "(?m)^- Key docs: (.*)$") { $lines.Add("- Key docs: $($Matches[1].Trim())") }
    else { $lines.Add("- Key docs: none recorded.") }
    $lines.Add("")
    $lines.Add("## Relationships")
    $lines.Add("")
    $lines.Add("- Realizes (Application/Component): none recorded.")
    $lines.Add("- Serves (Domain): none recorded.")
    $lines.Add("- Built on (Software): none recorded.")
    foreach ($line in $preserved) { $lines.Add($line) }
    return (($lines -join "`n") + "`n")
}

function Get-VaultSessionCounts {
    $counts = @{}
    if (-not (Test-Path -LiteralPath $vaultDir)) { return $counts }
    foreach ($f in (Get-ChildItem -LiteralPath $vaultDir -Filter *.md)) {
        $text = Get-Content -LiteralPath $f.FullName -Raw
        if ((Get-Tags $text) -contains "session-record" -and $text -match '(?m)^workspace: "\[\[([^\]]+)\]\]"') {
            $name = $Matches[1]
            if (-not $counts.ContainsKey($name)) { $counts[$name] = 0 }
            $counts[$name]++
        }
    }
    return $counts
}

function New-Index {
    $counts = @{ "session-record" = 0; "workspace" = 0; "ea-entity/repo" = 0; "analysis-report" = 0; "artifact-summary" = 0 }
    $wsLines = @(); $sessionLines = @(); $repoLines = @()
    $notes = @(Get-ChildItem -LiteralPath $vaultDir -Filter *.md | Where-Object { $_.Name -ne "index.md" })
    foreach ($f in $notes) {
        $text = Get-Content -LiteralPath $f.FullName -Raw
        $tags = Get-Tags $text
        foreach ($t in $tags) { if ($counts.ContainsKey($t)) { $counts[$t]++ } }
        if ($f.BaseName -match "^repo-(.+)$") {
            $split = Split-Frontmatter $text
            $remote = if ($split.Props.ContainsKey("remote")) { $split.Props["remote"] } else { "" }
            $repoLines += [pscustomobject]@{ Base = $f.BaseName; Name = $Matches[1]; Remote = $remote }
        }
        if ($tags -contains "workspace") {
            $split = Split-Frontmatter $text
            $kind = if ($split.Props.ContainsKey("kind")) { $split.Props["kind"] } else { "folder" }
            $last = if ($split.Props.ContainsKey("last-used")) { $split.Props["last-used"] } else { "" }
            $n = if ($split.Props.ContainsKey("sessions")) { $split.Props["sessions"] } else { "0" }
            $wsLines += "- [[$($f.BaseName)]] - $kind, last-used $last, $n session record(s)"
        }
        if ($tags -contains "session-record") {
            $split = Split-Frontmatter $text
            $cap = if ($split.Props.ContainsKey("captured")) { $split.Props["captured"] } else { "" }
            $proj = if ($split.Props.ContainsKey("project")) { $split.Props["project"] } else { "" }
            $sessionLines += [pscustomobject]@{ Base = $f.BaseName; Captured = $cap; Project = $proj }
        }
    }
    $idx = [System.Collections.Generic.List[string]]::new()
    $idx.Add("---")
    $idx.Add("type: index")
    $idx.Add("generated: true")
    $idx.Add("---")
    $idx.Add("")
    $idx.Add("# Second Brain - Index")
    $idx.Add("")
    $idx.Add("Generated $((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')) by convert-to-brain.ps1. Presentation, never truth - every fact here derives from the notes.")
    $idx.Add("")
    $idx.Add("## Counts")
    $idx.Add("")
    foreach ($key in ($counts.Keys | Sort-Object)) { $idx.Add("- ``$key``: $($counts[$key])") }
    $seamCount = 0
    $seamDir = Join-Path $vaultDir "artifacts"
    if (Test-Path -LiteralPath $seamDir) { $seamCount = @(Get-ChildItem -LiteralPath $seamDir -File).Count }
    $idx.Add("- Artifacts: $seamCount")
    $idx.Add("")
    $idx.Add("## Workspaces")
    $idx.Add("")
    if ($wsLines.Count) { foreach ($l in ($wsLines | Sort-Object)) { $idx.Add($l) } } else { $idx.Add("- none yet") }
    $idx.Add("")
    $idx.Add("## Repos")
    $idx.Add("")
    if ($repoLines.Count) { foreach ($r in ($repoLines | Sort-Object Name)) { $idx.Add("- [[$($r.Base)]] - $($r.Remote)") } } else { $idx.Add("- none yet") }
    $idx.Add("")
    $idx.Add("## Recent session records")
    $idx.Add("")
    $recent = @($sessionLines | Sort-Object -Property Captured -Descending | Select-Object -First 12)
    if ($recent.Count) { foreach ($s in $recent) { $idx.Add("- [[$($s.Base)]] - $($s.Captured) - $($s.Project)") } } else { $idx.Add("- none yet") }
    return (($idx -join "`n") + "`n")
}

if ($MigrateTaxonomy) {
    Write-Output "taxonomy migration (cs013):"
    $changedGraph = $false
    if (-not (Test-Path -LiteralPath $vaultDir)) {
        Write-Output "  vault not found - nothing to migrate"
    } else {
        foreach ($f in (Get-ChildItem -LiteralPath $vaultDir -Filter "*.md")) {
            if ($f.Name -eq "index.md") { continue }
            $text = Get-Content -LiteralPath $f.FullName -Raw
            $m = [regex]::Match($text, "(?s)\A---\r?\n(.*?)\r?\n---\r?\n(.*)\z")
            if (-not $m.Success) { continue }
            $front = $m.Groups[1].Value
            $body = $m.Groups[2].Value
            $newFront = $front -replace "(?m)^(\s*- )reference/analysis-report\s*$", '${1}analysis-report'
            $newFront = (($newFront -split "\r?\n" | Where-Object { $_ -notmatch "^\s*- list\s*$" }) -join "`n")
            if ($newFront -eq $front) { continue }
            if ($DryRun) { Write-Output "  would retag: $($f.Name) (reference/analysis-report -> analysis-report; list tag dropped where present)" }
            else {
                Set-Content -LiteralPath $f.FullName -Value ("---`n" + $newFront + "`n---`n" + $body) -NoNewline -Encoding utf8
                Write-Output "  retagged: $($f.Name)"
            }
        }
        $graphPath = Join-Path $vaultDir ".obsidian\graph.json"
        if (Test-Path -LiteralPath $graphPath) {
            $graph = Get-Content -LiteralPath $graphPath -Raw | ConvertFrom-Json
            if ($graph.search -eq "-file:index") { $graph.search = "-file:index -path:artifacts"; $changedGraph = $true }
            foreach ($g in @($graph.colorGroups)) {
                if ($g.query -eq "tag:#reference") { $g.query = "tag:#analysis-report"; $changedGraph = $true }
            }
            if (@($graph.colorGroups | Where-Object { $_.query -eq "tag:#artifact-summary" }).Count -eq 0) {
                $graph.colorGroups = @($graph.colorGroups) + [pscustomobject]@{ query = "tag:#artifact-summary"; color = [pscustomobject]@{ a = 1; rgb = 10607936 } }
                $changedGraph = $true
            }
            if ($changedGraph) {
                if ($DryRun) { Write-Output "  would update: .obsidian\graph.json (seam exclusion, color-group retarget, artifact-summary group)" }
                else { Set-Content -LiteralPath $graphPath -Value ($graph | ConvertTo-Json -Depth 10) -NoNewline -Encoding utf8; Write-Output "  updated: .obsidian\graph.json" }
            }
        }
        if ($DryRun) { Write-Output "  index: would regenerate" }
        else { Set-Content -LiteralPath (Join-Path $vaultDir "index.md") -Value (New-Index) -NoNewline -Encoding utf8; Write-Output "  index regenerated" }
    }
    if (-not $DryRun) { Write-Output "taxonomy migration: complete" }
}

if ($DryRun) {
    Write-Output "DRY RUN - nothing will be written"
    Write-Output ""
    Write-Output "Session records:"
    foreach ($item in $sessionItems) {
        $state = if ($item.TargetExists) { "SKIP (exists)" } else { "NEW" }
        Write-Output "  $state -> $Vault/$($item.File) (project: $($item.Project))"
    }
    Write-Output ""
    Write-Output "Analysis reports:"
    foreach ($item in $artifactItems) {
        $state = if ($item.TargetExists) { "SKIP (exists)" } else { "NEW" }
        Write-Output "  $state -> $Vault/$($item.File) (project: $($item.Project))"
    }
    Write-Output ""
    Write-Output "Artifact transport (seam):"
    foreach ($item in $seamItems) {
        $seamTarget = Join-Path (Join-Path $vaultDir "artifacts") $item.File
        $state = if (Test-Path -LiteralPath $seamTarget) { "SKIP (exists)" } else { "NEW" }
        Write-Output "  $state -> $Vault/artifacts/$($item.File) + reference note $(Get-ReferenceNoteName $item).md (project: $($item.Project))"
    }
    Write-Output ""
    Write-Output "Workspaces:"
    foreach ($name in ($workspaces.Keys | Sort-Object)) {
        $ws = $workspaces[$name]
        $state = if ($ws.NoteExists) { "UPDATE" } else { "CREATE" }
        $type = $ws.Kind
        $remoteLine = if ($ws.Remote) { "remote $($ws.Remote)" } else { "no remote" }
        Write-Output "  $state -> $Vault/$name.md ($type, $remoteLine, source count $($ws.SourceCount))"
        if ($ws.Remote) {
            $repoState = if (Test-Path -LiteralPath (Join-Path $vaultDir "repo-$name.md")) { "UPDATE" } else { "CREATE" }
            Write-Output "    repo note: $repoState -> $Vault/repo-$name.md"
        }
    }
    Write-Output ""
    Write-Output "index.md: regenerate"
    exit 0
}

New-Item -ItemType Directory -Force -Path $vaultDir | Out-Null
$written = 0; $skipped = 0
foreach ($item in $sessionItems) {
    $target = Join-Path $vaultDir $item.File
    if (Test-Path -LiteralPath $target) { $skipped++ }
    else { Set-Content -LiteralPath $target -Value (New-SessionNote $Item) -NoNewline -Encoding utf8; $written++ }
}

# The vault session map (cs014): built once, before the seam pass - the
# session records are already written, so this run's ids resolve for both
# the reference notes and the analysis notes.
$sessionMap = Get-VaultSessionMap

# Artifact transport pass (cs013; link configuration cs014): kind:artifact
# posts preserve the raw content byte-identical in the seam and write one
# reference note each - before the analysis notes so same-run links
# resolve. The reference note is always linked to its creating session
# (the post's session id resolved against the vault's session records,
# omitted when unresolvable) and carries exactly one contextual anchor:
# a set member anchors exclusively via its analysis report (no workspace),
# a standalone matches the analysis-report shape. The seam filename is the
# identity binding and the idempotency check; a reference-note name
# collision reports loudly and never overwrites.
$seamWritten = 0; $seamSkipped = 0; $seamCollisions = 0
if ($seamItems.Count) {
    $seamDir = Join-Path $vaultDir "artifacts"
    New-Item -ItemType Directory -Force -Path $seamDir | Out-Null
    $claimed = Get-ClaimedReferenceSlugs
    foreach ($item in $seamItems) {
        $seamTarget = Join-Path $seamDir $item.File
        if (Test-Path -LiteralPath $seamTarget) { $seamSkipped++; continue }
        Set-Content -LiteralPath $seamTarget -Value $item.Body -NoNewline -Encoding utf8
        $seamWritten++
        $refName = "$(Get-ReferenceNoteName $item).md"
        $refTarget = Join-Path $vaultDir $refName
        if (Test-Path -LiteralPath $refTarget) {
            Write-Output "COLLISION: reference note $refName already exists - the artifact's slug is not unique; the note was not overwritten (seam file written)"
            $seamCollisions++
        } else {
            $sid = if ($item.Props.ContainsKey("session") -and $item.Props["session"]) { $item.Props["session"] } else { "" }
            $link = if ($sid -and $sessionMap.ContainsKey($sid)) { $sessionMap[$sid] } else { $null }
            $isSetMember = $claimed.Contains((Get-ReferenceNoteName $item))
            Set-Content -LiteralPath $refTarget -Value (New-ReferenceNote $item $link $isSetMember) -NoNewline -Encoding utf8
        }
    }
}

# Artifact pass (cs010): write-once, after the session records so same-run
# session resolution sees the notes this run just wrote.
$artifactWritten = 0; $artifactSkipped = 0
if ($artifactItems.Count) {
    foreach ($item in $artifactItems) {
        $target = Join-Path $vaultDir $item.File
        if (Test-Path -LiteralPath $target) { $artifactSkipped++ }
        else {
            $link = $null
            $sid = if ($item.Props.ContainsKey("session") -and $item.Props["session"]) { $item.Props["session"] } else { "" }
            if ($sid -and $sessionMap.ContainsKey($sid)) { $link = $sessionMap[$sid] }
            Set-Content -LiteralPath $target -Value (New-ArtifactNote $Item $link) -NoNewline -Encoding utf8
            $artifactWritten++
        }
    }
}

$vaultCounts = Get-VaultSessionCounts
$wsCreated = 0; $wsUpdated = 0; $repoCreated = 0; $repoUpdated = 0
foreach ($name in ($workspaces.Keys | Sort-Object)) {
    $ws = $workspaces[$name]
    $target = Join-Path $vaultDir "$name.md"
    $count = if ($vaultCounts.ContainsKey($name)) { $vaultCounts[$name] } else { 0 }
    $recent = @($sessionItems |
        Where-Object { $_.Project -eq $name } |
        Sort-Object -Property @{ Expression = { if ($_.Props.ContainsKey("captured")) { $_.Props["captured"] } else { "" } }; Descending = $true } |
        Select-Object -First 5 |
        ForEach-Object { [pscustomobject]@{ Base = $_.File -replace "\.md\z", ""; Title = Get-NoteTitle $_.Body } })
    if (Test-Path -LiteralPath $target) {
        Set-Content -LiteralPath $target -Value (Update-WorkspaceComputed $ws (Get-Content -LiteralPath $target -Raw) $count $recent) -NoNewline -Encoding utf8
        $wsUpdated++
    } else {
        Set-Content -LiteralPath $target -Value (New-WorkspaceNote $ws $count $recent) -NoNewline -Encoding utf8
        $wsCreated++
    }
    if ($ws.Remote) {
        $repoTarget = Join-Path $vaultDir "repo-$name.md"
        $agg = @()
        if ($boardKeysByProject.ContainsKey($name)) { $agg = @($boardKeysByProject[$name] | Sort-Object) }
        if (Test-Path -LiteralPath $repoTarget) {
            Set-Content -LiteralPath $repoTarget -Value (Update-RepoComputed $ws (Get-Content -LiteralPath $repoTarget -Raw) $agg) -NoNewline -Encoding utf8
            $repoUpdated++
        } else {
            Set-Content -LiteralPath $repoTarget -Value (New-RepoNote $ws $agg) -NoNewline -Encoding utf8
            $repoCreated++
        }
    }
}

Set-Content -LiteralPath (Join-Path $vaultDir "index.md") -Value (New-Index) -NoNewline -Encoding utf8

Write-Output "session records: $written written, $skipped skipped (already present)"
Write-Output "analysis notes: $artifactWritten written, $artifactSkipped skipped (already present)"
Write-Output "artifact notes: $seamWritten written, $seamSkipped skipped, $seamCollisions collisions (already present)"
Write-Output "workspaces: $wsCreated created, $wsUpdated updated"
Write-Output "repo notes: $repoCreated created, $repoUpdated updated"
Write-Output "index.md regenerated"
exit 0
