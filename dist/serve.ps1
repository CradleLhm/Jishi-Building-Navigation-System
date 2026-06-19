# Fluid Navigation - Portable HTTP Server
# No Node.js required. Works on any Windows system.

$port = 8080
$folder = Split-Path -Parent $MyInvocation.MyCommand.Path

$mimeTypes = @{
    ".html" = "text/html; charset=utf-8"
    ".js"   = "application/javascript; charset=utf-8"
    ".mjs"  = "application/javascript; charset=utf-8"
    ".css"  = "text/css; charset=utf-8"
    ".svg"  = "image/svg+xml"
    ".png"  = "image/png"
    ".jpg"  = "image/jpeg"
    ".jpeg" = "image/jpeg"
    ".gif"  = "image/gif"
    ".ico"  = "image/x-icon"
    ".json" = "application/json; charset=utf-8"
    ".woff" = "font/woff"
    ".woff2" = "font/woff2"
}

function Get-MimeType {
    param([string]$path)
    $ext = [System.IO.Path]::GetExtension($path).ToLower()
    if ($mimeTypes.ContainsKey($ext)) { return $mimeTypes[$ext] }
    return "application/octet-stream"
}

function Serve-Request {
    param($stream, $requestPath)

    if ($requestPath -eq "/") { $requestPath = "/index.html" }
    $filePath = Join-Path $folder $requestPath.TrimStart("/").Replace("/", "\")

    if (Test-Path $filePath -PathType Leaf) {
        $bytes = [System.IO.File]::ReadAllBytes($filePath)
        $mime = Get-MimeType $filePath
        $header = "HTTP/1.1 200 OK`r`nContent-Type: $mime`r`nContent-Length: $($bytes.Length)`r`nAccess-Control-Allow-Origin: *`r`nCache-Control: no-cache`r`n`r`n"
        $stream.Write([System.Text.Encoding]::ASCII.GetBytes($header), 0, $header.Length)
        $stream.Write($bytes, 0, $bytes.Length)
    } else {
        $body = "404 Not Found"
        $header = "HTTP/1.1 404 Not Found`r`nContent-Type: text/plain`r`nContent-Length: $($body.Length)`r`n`r`n"
        $stream.Write([System.Text.Encoding]::ASCII.GetBytes($header), 0, $header.Length)
        $stream.Write([System.Text.Encoding]::UTF8.GetBytes($body), 0, $body.Length)
    }
}

$listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, $port)
$listener.Start()

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Fluid Navigation Server" -ForegroundColor Green
Write-Host "  http://localhost:$port" -ForegroundColor Yellow
Write-Host "  Press Ctrl+C to stop" -ForegroundColor Gray
Write-Host "========================================" -ForegroundColor Cyan

try {
    while ($true) {
        $client = $listener.AcceptTcpClient()
        $stream = $client.GetStream()
        $reader = New-Object System.IO.StreamReader($stream)
        $line = $reader.ReadLine()
        if ($line -match "^GET\s+(\S+)") {
            Serve-Request -stream $stream -requestPath $Matches[1]
        }
        $stream.Close()
        $client.Close()
    }
} finally {
    $listener.Stop()
}
