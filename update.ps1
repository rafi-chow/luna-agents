# Online updater. Fetch only the pinned source revision.
# Review before running. Updates Luna files and removes the stale researcher.
# The backup includes every existing target. settings.json is never installed.
& {
  $ErrorActionPreference = 'Stop'
  if (-not $env:USERPROFILE) { throw 'USERPROFILE is required.' }
  $dest = Join-Path $env:USERPROFILE '.pi/agent'
  $stale = 'agents/researcher.md'
  $files = [ordered]@{
    'AGENTS.md' = 'c143634eaf9d86f7e5b4cf238bfcaaed95551fcfd387cac9d6e2a44eb92a1155'
    'agents/planner.md' = 'b79dff1123252e3c29a8d8d240cfefa302366ef13b68f039f74f39121fda9378'
    'agents/reviewer.md' = '4bbec97c630b8db6e238620b492896ec4891312c12e2f643f7be47acefb4c636'
    'agents/scout.md' = 'a07ee6d954bb875ec27ccf4e4f2ee62ec8694a9c1bddc89f8b1a09a2dde6c432'
    'agents/worker.md' = '83c3b8d8a20e895028573adbff6fbe296657ecd756fa413dbcb195541020c618'
    'prompts/analyze.md' = '13f5653ff7e7420570591692b6b9d2c928d0600d0b2824f9de8a264dc1d3e172'
    'prompts/verify.md' = '1b15c3c2ad80d6445259ca85148d271772df6d2c04f214cf7df04815b28dcc96'
    'skills/THIRD-PARTY.md' = '15c67b4615ad385fee6f6a4b2c54a6dbd6bc37afad1d174d3ac5718fb5a4c74d'
    'skills/code-simplification/SKILL.md' = 'e13b433345e6bf425c3625442ac1b3507b371c18d7ea3e3db822da7a7f742a29'
    'skills/doubt-driven-development/SKILL.md' = '980c69c09776544463f70aefff6bfda94ee6910bfe9c836c17e866d29f349f78'
    'skills/doubt-driven-development/references/shared/orchestration-patterns.md' = '61e543d86f19f86b83074f8c1c769455c7085a2c72dd47b1da21a8c63785be4a'
    'skills/security-and-hardening/SKILL.md' = '61eb8050566ffab5ab0f891c247cacae615f685b83f0d9e02283561761ea692b'
    'skills/security-and-hardening/references/hardening-patterns.md' = '30823c1650d32776636382a239ed1553d2f89020a10ff5b0d3aa9ed1063aeaca'
    'skills/security-and-hardening/references/shared/security-checklist.md' = 'f3b3c226fad0c11df5c2e4f658c045064954ced9b5dca460ea92a0c33babf8d0'
    'skills/source-driven-development/SKILL.md' = '36d95022095067b424c533041132e03577be99d4eb8165d30d76f1bb719e04c8'
    'skills/systematic-debugging/SKILL.md' = '4dde5f76c1be1fa303299b7396dfe628ea91ed46e77287886894192647ef7ea8'
    'skills/systematic-debugging/condition-based-waiting-example.ts' = '40ae5ebe497fdf310200e43fe986552546d0a22837c0d39e855db1cfd33eb88e'
    'skills/systematic-debugging/condition-based-waiting.md' = 'e8318032f57e4c93727f426a4a54c7ece688b5e5303061f8bf987d0c926918bd'
    'skills/systematic-debugging/defense-in-depth.md' = '09859b8ddde6fc68802c82565308403f9e19dbd8014c9760be6160dcf25f6f41'
    'skills/systematic-debugging/root-cause-tracing.md' = 'e3aa96550269cbf194534fd80d544e439849ffcba50b73246fed6b4ce0f17179'
    'skills/verification-before-completion/SKILL.md' = '2befe7fc55bcadaa3d97dd9e8efeb633d2561c0ebe74c5a8b17c4d9e7e4520b3'
  }
  $id = [guid]::NewGuid().ToString('N')
  $stage = Join-Path ([IO.Path]::GetTempPath()) "luna-stage-$id"
  $backup = Join-Path $dest "luna-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')-$id"
  New-Item -ItemType Directory -Path $stage | Out-Null
  try {
    $base = 'https://raw.githubusercontent.com/rafi-chow/luna-agents/51f9bb8beb4b1ab7e1757c4f1d0e686f01e1f4ab'
    foreach ($file in $files.Keys) {
      $out = Join-Path $stage $file
      New-Item -ItemType Directory -Force -Path (Split-Path $out) | Out-Null
      Invoke-WebRequest -Uri "$base/$file" -OutFile $out -UseBasicParsing
    }
    # Check the entire release before making any profile changes.
    foreach ($file in $files.Keys) {
      $source = Join-Path $stage $file
      if ((Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash -ne $files[$file]) {
        throw "Source bytes differ from the release for $file"
      }
    }

    # Finish ALL backups before the first overwrite or deletion.
    foreach ($file in (@($files.Keys) + $stale)) {
      $target = Join-Path $dest $file
      if (Test-Path -LiteralPath $target) {
        if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
          throw "Expected a file at $target"
        }
        $saved = Join-Path $backup $file
        New-Item -ItemType Directory -Force -Path (Split-Path $saved) | Out-Null
        Copy-Item -LiteralPath $target -Destination $saved
      }
    }
    foreach ($file in $files.Keys) {
      $target = Join-Path $dest $file
      New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
      Copy-Item -LiteralPath (Join-Path $stage $file) -Destination $target -Force
    }
    $obsolete = Join-Path $dest $stale
    if (Test-Path -LiteralPath $obsolete -PathType Leaf) {
      Remove-Item -LiteralPath $obsolete -Force
      Write-Output "Removed stale $stale"
    }
    if (Test-Path -LiteralPath $backup) { Write-Output "Backup: $backup" }
    Write-Output "Updated $($files.Count) files. settings.json untouched."
  } finally {
    Remove-Item -LiteralPath $stage -Recurse -Force
  }
}
