# ==============================================================================
# SERVEUR LOCAL POUR LE JEU INTIMITÉ & DÉFI (HTTP / FIREBASE / PAYGATE COMPATIBLE)
# ==============================================================================

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$port = 5000
$folder = $PSScriptRoot
if (-not $folder) { $folder = Get-Location }

$listener = New-Object System.Net.HttpListener
$url = "http://localhost:$port/"
$listener.Prefixes.Add($url)

try {
    $listener.Start()
    Write-Host "====================================================" -ForegroundColor Magenta
    Write-Host " SERVEUR LOCAL ACTIF : $url" -ForegroundColor Green
    Write-Host " Passerelle PayGateGlobal (Togo) opérationnelle !" -ForegroundColor Cyan
    Write-Host "====================================================" -ForegroundColor Magenta
    Start-Process $url

    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        # Add CORS Headers
        $response.AddHeader("Access-Control-Allow-Origin", "*")
        $response.AddHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        $response.AddHeader("Access-Control-Allow-Headers", "Content-Type, Accept")

        if ($request.HttpMethod -eq "OPTIONS") {
            $response.StatusCode = 200
            $response.OutputStream.Close()
            continue
        }

        $path = $request.Url.LocalPath.TrimStart('/')

        # Proxy endpoint for PayGateGlobal API Pay
        if ($path -eq "api/pay" -and $request.HttpMethod -eq "POST") {
            try {
                $reader = New-Object System.IO.StreamReader($request.InputStream)
                $body = $reader.ReadToEnd()
                $payRes = Invoke-RestMethod -Uri "https://paygateglobal.com/api/v1/pay" -Method Post -Body $body -ContentType "application/json"
                $jsonRes = $payRes | ConvertTo-Json -Compress
                $bytes = [System.Text.Encoding]::UTF8.GetBytes($jsonRes)
                $response.ContentType = "application/json; charset=utf-8"
                $response.ContentLength64 = $bytes.Length
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
            } catch {
                $errJson = '{"status": 1, "message": "' + $_.Exception.Message.Replace('"', '\"') + '"}'
                $bytes = [System.Text.Encoding]::UTF8.GetBytes($errJson)
                $response.ContentType = "application/json; charset=utf-8"
                $response.StatusCode = 500
                $response.ContentLength64 = $bytes.Length
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
            }
            $response.OutputStream.Close()
            continue
        }

        # Proxy endpoint for PayGateGlobal API Status (v2)
        if ($path -eq "api/status" -and $request.HttpMethod -eq "POST") {
            try {
                $reader = New-Object System.IO.StreamReader($request.InputStream)
                $body = $reader.ReadToEnd()
                $statusRes = Invoke-RestMethod -Uri "https://paygateglobal.com/api/v2/status" -Method Post -Body $body -ContentType "application/json"
                $jsonRes = $statusRes | ConvertTo-Json -Compress
                $bytes = [System.Text.Encoding]::UTF8.GetBytes($jsonRes)
                $response.ContentType = "application/json; charset=utf-8"
                $response.ContentLength64 = $bytes.Length
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
            } catch {
                $errJson = '{"status": 1, "message": "' + $_.Exception.Message.Replace('"', '\"') + '"}'
                $bytes = [System.Text.Encoding]::UTF8.GetBytes($errJson)
                $response.ContentType = "application/json; charset=utf-8"
                $response.StatusCode = 500
                $response.ContentLength64 = $bytes.Length
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
            }
            $response.OutputStream.Close()
            continue
        }

        if ([string]::IsNullOrWhiteSpace($path) -or $path -eq "/") {
            $path = "index.html"
        }

        $filePath = Join-Path $folder $path

        if (Test-Path $filePath -PathType Leaf) {
            $bytes = [System.IO.File]::ReadAllBytes($filePath)
            $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
            
            $contentType = switch ($ext) {
                ".html" { "text/html; charset=utf-8" }
                ".js"   { "application/javascript; charset=utf-8" }
                ".json" { "application/json; charset=utf-8" }
                ".css"  { "text/css; charset=utf-8" }
                ".png"  { "image/png" }
                ".jpg"  { "image/jpeg" }
                ".svg"  { "image/svg+xml" }
                default { "application/octet-stream" }
            }

            $response.ContentType = $contentType
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            $response.StatusCode = 404
            $msg = [System.Text.Encoding]::UTF8.GetBytes("Fichier non trouvé")
            $response.OutputStream.Write($msg, 0, $msg.Length)
        }

        $response.OutputStream.Close()
    }
} catch {
    Write-Host "Arrêt du serveur ou port occupé." -ForegroundColor Yellow
} finally {
    $listener.Stop()
}
