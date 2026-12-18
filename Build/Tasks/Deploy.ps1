Task 'Deploy' -Depends 'Init' {
    $lines

    # Load the module, read the exported functions, update the psd1 FunctionsToExport
    Set-ModuleFunctions -Name $env:BHPSModuleManifest

    # A "## !Deploy" CHANGELOG.md line can optionally pin an exact version, e.g. "## !Deploy 1.12.0" --
    # used below for both the version bump and the deploy gate further down, so it's read once up front.
    $ChangeLogPath = "$ProjectRoot/CHANGELOG.md"
    $DeployPattern = '^## !Deploy(?:\s+(?<Version>\d+(?:\.\d+){1,3}))?\s*$'
    $ChangeLog = if (Test-Path $ChangeLogPath) { Get-Content $ChangeLogPath }
    $DeployLine = $ChangeLog | Where-Object { $_ -match $DeployPattern } | Select-Object -First 1

    if ($DeployLine) {
        $null = $DeployLine -match $DeployPattern
        $RequestedVersion = $Matches.Version
    }

    # Bump the module version. An explicit version pinned via "## !Deploy x.x.x" is used as-is, after
    # checking it's newer than what's already published (so a stale/typo'd version can't ship); otherwise
    # it's just the next patch/build number from the Gallery, as before.
    try {
        if ($RequestedVersion) {
            [Version]$Version = $RequestedVersion

            # Reuses BuildHelpers' own Find-NugetPackage (which Get-NextPSGalleryVersion calls internally)
            # rather than pulling in a separate PowerShellGet dependency just for this check.
            try {
                $PublishedVersion = [Version](Find-NugetPackage -Name $env:BHProjectName -PackageSourceUrl 'https://www.powershellgallery.com/api/v2/' -IsLatest -ErrorAction 'Stop').Version
            }
            catch {
                $PublishedVersion = [Version]'0.0.0'
            }

            if ($Version -le $PublishedVersion) {
                throw "CHANGELOG.md requests deploying version [$Version], but [$PublishedVersion] is already published to the PowerShell Gallery. Use a version later than the current latest."
            }
        }
        else {
            $Version = Get-NextPSGalleryVersion -Name $env:BHProjectName -ErrorAction 'Stop'
        }

        Update-Metadata -Path $env:BHPSModuleManifest -PropertyName 'ModuleVersion' -Value $Version -ErrorAction 'Stop'
    }
    catch {
        throw "Failed to update version for '$env:BHProjectName': $_.`n"
    }

    # deploy.psdeploy.ps1 publishes the combined module built by CombineFunctionsAndStage, not the source --
    # its manifest was copied from source before this task bumped the version above, so it needs the same
    # updates applied to it directly too.
    if (Test-Path $StagingModuleManifestPath) {
        Set-ModuleFunctions -Name $StagingModuleManifestPath
        Update-Metadata -Path $StagingModuleManifestPath -PropertyName 'ModuleVersion' -Value $Version -ErrorAction 'Stop'

        # The PowerShell Gallery shows a version's release notes from the manifest's PrivateData.PSData.ReleaseNotes,
        # and PowerShellGet and PSResourceGet (and tools that use them) read them from there. The published manifest
        # gets this release's CHANGELOG.md section (the lines under "## !Deploy", up to the next heading), followed by
        # the value the source manifest has (a link to the whole change log). Only the staged copy is changed, so the
        # source manifest, which the build commits, keeps its own value. Not being able to set them (such as a
        # manifest with no ReleaseNotes key) doesn't stop the release.
        try {
            $ReleaseNotesSection = [System.Collections.Generic.List[string]]::new()
            $InDeploySection = $false
            foreach ($ChangeLogLine in @(Get-Content -Path $ChangeLogPath)) {
                if ($ChangeLogLine -match '^## ') {
                    if ($InDeploySection) { break }
                    $InDeploySection = $ChangeLogLine -match '^## !Deploy\b'
                    continue
                }
                if ($InDeploySection) { $ReleaseNotesSection.Add($ChangeLogLine) }
            }
            $ReleaseNotes = ($ReleaseNotesSection -join "`n").Trim()
            if ($ReleaseNotes) {
                $SourceReleaseNotes = (Import-PowerShellDataFile -Path $env:BHPSModuleManifest).PrivateData.PSData.ReleaseNotes
                if ($SourceReleaseNotes -and -not $ReleaseNotes.Contains($SourceReleaseNotes)) { $ReleaseNotes = "$ReleaseNotes`n`nFull change log: $SourceReleaseNotes" }
                Update-Metadata -Path $StagingModuleManifestPath -PropertyName 'ReleaseNotes' -Value $ReleaseNotes -ErrorAction 'Stop'
            }
            else {
                Write-Warning 'The ## !Deploy section of CHANGELOG.md is empty, so the published release notes are left as the manifest has them.'
            }
        }
        catch {
            Write-Warning "Could not set the release notes in the published manifest, so they're left as it has them: $_"
        }

        # Invoke-PSDeploy runs deploy.psdeploy.ps1 from inside the PSDeploy module's own function scope, which
        # can't see this task's local $StagingModulePath -- module scope boundaries block that. An environment
        # variable crosses the boundary instead.
        $env:BHStagingModulePath = $StagingModulePath
    }
    else {
        Write-Warning "Staging module not found at [$StagingModulePath] -- run the CombineFunctionsAndStage task first. Falling back to publishing directly from source."
    }

    if ($DeployLine) {

        $Params = @{
            Path    = "$ProjectRoot/Build/deploy.psdeploy.ps1"
            Force   = $true
            Recurse = $false
        }

        # Cleared up front so a stale value from an earlier invocation in the same process can't make a
        # skipped deploy look like it happened -- deploy.psdeploy.ps1 only sets this when its own gate
        # (branch/build-system/API key) actually lets the Gallery deploy run.
        Remove-Item Env:\PSGalleryDeployAttempted -ErrorAction 'SilentlyContinue'

        Invoke-PSDeploy @Verbose @Params

        if ($env:PSGalleryDeployAttempted -eq 'true') {
            # Update ChangeLog with deployment version and date
            $ChangeLog = $ChangeLog -replace $DeployPattern, "## [$Version] - $(Get-Date -Format 'yyyy-MM-dd')"
            Set-Content -Path $ChangeLogPath -Value $ChangeLog

            # Signal to the pipeline that a real deploy happened, so the GitHubRelease step (which runs as
            # a later, separate step in the same job) knows to run - it can't infer this safely on its own,
            # since $Version above is (re)computed on every build regardless of whether this branch runs.
            if ($env:GITHUB_OUTPUT) {
                "DidDeploy=true" | Out-File -FilePath $env:GITHUB_OUTPUT -Append
            }
        }
        else {
            Write-Host "CHANGELOG.md requested a deploy via '## !Deploy', but deploy.psdeploy.ps1's own gate (branch/build-system/API key) skipped it. Leaving CHANGELOG.md unchanged."
        }
    }
    elseif ($ChangeLog) {
        Write-Host 'CHANGELOG.md did not contain ## !Deploy. Skipping deployment.'
    }
    else {
        Write-Host "$ChangeLogPath not found. Skipping deployment."
    }
}
