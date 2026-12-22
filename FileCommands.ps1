function CreateHardLinks {
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Source,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string]$Dest
    )

    $Source = $Source.TrimEnd('\', '/')
    $Dest   = $Dest.TrimEnd('\', '/')

    if (!(Test-Path $Source)) {
        Write-Error "Source folder does not exist: $Source"
        return
    }

    $sourceRoot = [System.IO.Path]::GetPathRoot($Source)
    $destRoot   = [System.IO.Path]::GetPathRoot($Dest)
    if ($sourceRoot -ne $destRoot) {
        Write-Error "Hard links require source and destination to be on the same volume (source: $sourceRoot, dest: $destRoot)"
        return
    }

    $success = 0
    $skipped = 0
    $failed  = 0

    Get-ChildItem -Path $Source -Recurse -File | ForEach-Object {
        $file     = $_
        $relative = [System.IO.Path]::GetRelativePath($Source, $file.FullName)
        $destFile = Join-Path $Dest $relative
        $destDir  = Split-Path $destFile

        if (!(Test-Path $destDir)) {
            try {
                New-Item -ItemType Directory -Path $destDir -Force -ErrorAction Stop | Out-Null
            } catch {
                Write-Warning "Failed to create directory '$destDir': $($_.Exception.Message)"
                $failed++
                return
            }
        }

        if (Test-Path $destFile) {
            $skipped++
            return
        }

        try {
            New-Item -ItemType HardLink -Path $destFile -Target $file.FullName -ErrorAction Stop | Out-Null
            $success++
        } catch {
            Write-Warning "Failed to create hard link '$($file.FullName)': $($_.Exception.Message)"
            $failed++
        }
    }

    Write-Host "Done. Created: $success | Skipped: $skipped | Failed: $failed"
}

function CompressVideo {
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )

    if (!(Test-Path -LiteralPath $Path -PathType Leaf)) {
        Write-Error "Video file does not exist: $Path"
        return
    }

    $video  = Get-Item -LiteralPath $Path
    $output = Join-Path $video.DirectoryName "$($video.BaseName)-out.mp4"

    ffmpeg -i $video.FullName -c:v libx264 -b:v 800k -c:a aac -b:a 96k $output
}

function FileCommands {
    $commands = @(
        [Command]::new('CreateHardLinks', 'Creates hard links for all files in a folder tree (same volume only)', @(
            [CommandParameter]::new('Source', $true),
            [CommandParameter]::new('Dest', $true)
        ))
        [Command]::new('CompressVideo', 'Compresses a video with ffmpeg (H.264 800k, AAC 96k) into <name>-out.mp4 (alias: cv)', @(
            [CommandParameter]::new('Path', $true)
        ))
    )

    return $commands
}
