# Set the background and text color
$Host.UI.RawUI.BackgroundColor = "Black"
$Host.UI.RawUI.ForegroundColor = "Green"

# Base URL for Ordinals content
$baseOrdinalUrl = "https://ordinals.com/content/"

# Define commands and their descriptions
$adbCommands = @(
    @{
        Description = "Fetch NFT";
        Params = @("inscriptionId", "outputFileName")
        Command = {
            param ($inscriptionId, $outputFileName)
            $fullContentUrl = "$baseOrdinalUrl$inscriptionId"
            $desktopPath = Join-Path $env:USERPROFILE "Desktop"
            $outputPath = Join-Path $desktopPath $outputFileName
            Write-Host "Attempting to download Ordinal content" -ForegroundColor Green
            try {
                Invoke-WebRequest -Uri $fullContentUrl `
                                  -OutFile $outputPath `
                                  -TimeoutSec 120 `
                                  -MaximumRedirection 10 `
                                  -Headers @{"User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"} `
                                  -ErrorAction Stop
                Write-Host "Ordinal content successfully downloaded to: $outputPath" -ForegroundColor Green
            } catch {
                Write-Error "Failed to download Ordinal content."
                Write-Error "Error Details: $($_.Exception.Message)"
                Write-Error "Possible reasons: The inscription ID is incorrect, the server is blocking downloads, or there's a network issue."
            }
        };
    }
)

# --- Menu Logic ---
function Show-Menu {
    Clear-Host
    Write-Host "walrus NFT (Bitcoin Ordinals)" -ForegroundColor Green
    for ($i = 0; $i -lt $adbCommands.Count; $i++) {
        Write-Host "$($i + 1). $($adbCommands[$i].Description)"
    }
    Write-Host "$($adbCommands.Count + 1). Exit"
    return Read-Host "`nChoice"
}

function Run-ADBCommand {
    param ($index)
    $entry = $adbCommands[$index]
    if ($entry.Params) {
        $params = @{}
        foreach ($p in $entry.Params) { $params[$p] = Read-Host "Enter $($p)" }
        & $entry.Command @params
    } else { & $entry.Command }
    Read-Host "`nDone. Press Enter..."
}

while ($true) {
    $c = Show-Menu
    if ($c -eq ($adbCommands.Count + 1)) { exit }
    if ($c -match '^\d+$' -and $c -le $adbCommands.Count) { Run-ADBCommand ([int]$c - 1) }
}