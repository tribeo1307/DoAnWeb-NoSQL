param(
    [string]$BaseUrl = 'http://localhost:52739',
    [string]$PreviewConfigPath = (Join-Path $PSScriptRoot '../../.task-artifacts/redis/http-site/Web.config')
)
$ErrorActionPreference = 'Stop'
if(!([Uri]$BaseUrl).IsLoopback) { throw 'Offline tests require a local isolated preview.' }
$configurationPath=[IO.Path]::GetFullPath($PreviewConfigPath)
$original=[IO.File]::ReadAllBytes($configurationPath)
[xml]$config=[Text.Encoding]::UTF8.GetString($original).TrimStart([char]0xFEFF)
if(!(($config.configuration.appSettings.add | Where-Object key -EQ 'Redis.KeyPrefix').value.StartsWith('DoAnWeb:redis_tests:'))) {
    throw 'Never change the application Redis connection during offline tests.'
}
if($config.configuration.'system.net'.mailSettings.smtp.deliveryMethod -ne 'SpecifiedPickupDirectory') { throw 'Test SMTP must use local pickup.' }
$session=[Microsoft.PowerShell.Commands.WebRequestSession]::new()
$checks=0
function Check($condition,[string]$label) {
    if(!$condition) { throw "FAIL: $label" }
    $script:checks++; "PASS: $label"
}
try {
    ($config.configuration.connectionStrings.add | Where-Object name -EQ 'Redis').SetAttribute('connectionString','127.0.0.1:6399,abortConnect=false,connectTimeout=100,syncTimeout=100,connectRetry=0')
    $config.Save($configurationPath)
    $homeResponse=Invoke-WebRequest -Uri "$BaseUrl/Home/Index" -WebSession $session -TimeoutSec 60
    Check ($homeResponse.StatusCode -eq 200) 'homepage works with Redis disconnected'
    $product=[regex]::Match($homeResponse.Content,'/SanPham/ChiTietSP/(\d+)').Groups[1].Value
    if(!$product) { throw 'No SQL product found for offline test.' }
    $detail=Invoke-WebRequest -Uri "$BaseUrl/SanPham/ChiTietSP/$product" -WebSession $session -TimeoutSec 60
    Check ($detail.StatusCode -eq 200 -and [Net.WebUtility]::HtmlDecode($detail.Content).Contains('Đánh giá sản phẩm')) 'product cache falls back to SQL and preserves Vietnamese'
    $cart=Invoke-WebRequest -Uri "$BaseUrl/GioHang/GetCartCount" -WebSession $session -Headers @{'X-Requested-With'='XMLHttpRequest'} -SkipHttpErrorCheck -TimeoutSec 30
    $cartJson=$cart.Content | ConvertFrom-Json
    Check ($cart.StatusCode -eq 503 -and $cartJson.success -eq $false -and $cartJson.message.Contains('giỏ hàng')) 'unavailable cart returns retry message, not an empty replacement cart'
    $forgot=Invoke-WebRequest -Uri "$BaseUrl/Account/ForgotPassword" -WebSession $session -TimeoutSec 30
    $token=[regex]::Match($forgot.Content,'<input[^>]*name="__RequestVerificationToken"[^>]*value="([^"]+)"').Groups[1].Value
    $otp=Invoke-WebRequest -Uri "$BaseUrl/Account/ForgotPassword" -Method Post -Body @{Email='offline@example.invalid';__RequestVerificationToken=[Net.WebUtility]::HtmlDecode($token)} -WebSession $session -TimeoutSec 30
    Check ($otp.StatusCode -eq 200 -and [Net.WebUtility]::HtmlDecode($otp.Content).Contains('Chưa gửi được mã OTP')) 'OTP request reports temporary failure without changing a password'
    "SUCCESS: $checks offline HTTP assertions."
}
finally { [IO.File]::WriteAllBytes($configurationPath,$original) }
