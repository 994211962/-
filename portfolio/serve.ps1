$port = 8899
$http = [System.Net.HttpListener]::new()
$http.Prefixes.Add("http://localhost:$port/")
$http.Start()
$base = $PSScriptRoot
if (-not $base) { $base = Split-Path -Parent $MyInvocation.MyCommand.Path }
Write-Output ""
Write-Output "============================================"
Write-Output "  林杰涛 · 摄影摄像作品集 - 本地服务器"
Write-Output "  地址: http://localhost:$port"
Write-Output "  浏览器将自动打开..."
Write-Output "  按 Ctrl+C 停止服务器"
Write-Output "============================================"
Write-Output ""
Start-Process "http://localhost:$port/"
while ($http.IsListening) {
  $ctx = $http.GetContext()
  $url = $ctx.Request.Url.LocalPath
  if ($url -eq '/') { $url = '/index-standalone.html' }
  $relPath = $url -replace '/', [System.IO.Path]::DirectorySeparatorChar
  $relPath = $relPath.TrimStart([System.IO.Path]::DirectorySeparatorChar)
  $file = Join-Path $base $relPath
  if (Test-Path $file -PathType Leaf) {
    $ext = [System.IO.Path]::GetExtension($file).ToLower()
    $ct = @{'.html'='text/html; charset=utf-8';'.css'='text/css';'.js'='application/javascript';'.jpg'='image/jpeg';'.jpeg'='image/jpeg';'.png'='image/png';'.svg'='image/svg+xml';'.json'='application/json';'.mp4'='video/mp4';'.mov'='video/quicktime';'.ico'='image/x-icon';'.woff2'='font/woff2';'.woff'='font/woff'}
    $mime = $ct[$ext]
    if (-not $mime) { $mime = 'application/octet-stream' }
    $bytes = [System.IO.File]::ReadAllBytes($file)
    $ctx.Response.ContentType = $mime
    $ctx.Response.ContentLength64 = $bytes.Length
    $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
  } else {
    $msg = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found: $url")
    $ctx.Response.StatusCode = 404
    $ctx.Response.ContentType = 'text/plain'
    $ctx.Response.ContentLength64 = $msg.Length
    $ctx.Response.OutputStream.Write($msg, 0, $msg.Length)
  }
  $ctx.Response.OutputStream.Close()
}
