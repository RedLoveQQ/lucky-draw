param(
  [int]$Port = 8765,
  [string]$Root = $PSScriptRoot
)

$ErrorActionPreference = "Stop"
$v4 = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, $Port)
$v4.Start()

$listeners = @($v4)
try {
  $v6 = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::IPv6Loopback, $Port)
  $v6.Start()
  $listeners += $v6
} catch {
  # IPv6 loopback optional
}

Write-Host "Lucky Draw server running at http://localhost:$Port/"
[Console]::Out.Flush()

$rootFull = [System.IO.Path]::GetFullPath($Root)

function Handle-Client($client) {
  try {
    $stream = $client.GetStream()
    $reader = New-Object System.IO.StreamReader($stream, [System.Text.Encoding]::ASCII, $false, 1024, $true)
    $requestLine = $reader.ReadLine()
    while ($true) {
      $line = $reader.ReadLine()
      if ([string]::IsNullOrEmpty($line)) { break }
    }

    $reqPath = "/"
    if ($requestLine -match '^\S+\s+([^\s\?]+)') {
      $reqPath = $Matches[1]
    }
    $relPath = $reqPath.TrimStart('/')
    if ([string]::IsNullOrWhiteSpace($relPath)) { $relPath = "index.html" }

    $candidate = [System.IO.Path]::GetFullPath((Join-Path $rootFull $relPath))
    $insideRoot = $candidate.StartsWith($rootFull, [System.StringComparison]::OrdinalIgnoreCase)

    if ($insideRoot -and (Test-Path $candidate -PathType Leaf)) {
      $ext = [System.IO.Path]::GetExtension($candidate).ToLowerInvariant()
      $contentType = switch ($ext) {
        ".html" { "text/html; charset=utf-8" }
        ".css"  { "text/css; charset=utf-8" }
        ".js"   { "application/javascript; charset=utf-8" }
        default { "application/octet-stream" }
      }
      $body = [System.IO.File]::ReadAllBytes($candidate)
      $header = "HTTP/1.1 200 OK`r`nContent-Type: $contentType`r`nContent-Length: $($body.Length)`r`nConnection: close`r`n`r`n"
      $headerBytes = [System.Text.Encoding]::ASCII.GetBytes($header)
      $stream.Write($headerBytes, 0, $headerBytes.Length)
      $stream.Write($body, 0, $body.Length)
    } else {
      $body = [System.Text.Encoding]::UTF8.GetBytes("Not Found")
      $header = "HTTP/1.1 404 Not Found`r`nContent-Type: text/plain; charset=utf-8`r`nContent-Length: $($body.Length)`r`nConnection: close`r`n`r`n"
      $headerBytes = [System.Text.Encoding]::ASCII.GetBytes($header)
      $stream.Write($headerBytes, 0, $headerBytes.Length)
      $stream.Write($body, 0, $body.Length)
    }
    $stream.Flush()
  } finally {
    $client.Close()
  }
}

try {
  while ($true) {
    $readList = New-Object System.Collections.ArrayList
    foreach ($l in $listeners) { [void]$readList.Add($l.Server) }
    [System.Net.Sockets.Socket]::Select($readList, $null, $null, 250000)
    foreach ($sock in $readList) {
      foreach ($l in $listeners) {
        if ($l.Server -eq $sock) {
          Handle-Client ($l.AcceptTcpClient())
        }
      }
    }
  }
} finally {
  foreach ($l in $listeners) { $l.Stop() }
}
