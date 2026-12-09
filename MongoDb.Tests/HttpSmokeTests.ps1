param(
    [string]$BaseUrl = 'http://localhost:52738',
    [string]$PreviewConfigPath = (Join-Path $PSScriptRoot '../../.task-artifacts/mongodb/http-site/Web.config')
)
$ErrorActionPreference = 'Stop'
$baseUri = [Uri]$BaseUrl
if ($baseUri.Host -notin @('localhost','127.0.0.1')) { throw 'HTTP smoke tests must run against a local isolated preview.' }
[xml]$previewConfig = Get-Content -Raw -LiteralPath $PreviewConfigPath
$database = ($previewConfig.configuration.appSettings.add | Where-Object key -EQ 'MongoDB.DatabaseName').value
if ($database -notmatch '^doanweb_feedback_http_test_[a-f0-9]{32}$') { throw 'The preview must use a unique HTTP test database.' }
Add-Type -AssemblyName System.Net.Http
$script:checks = 0
$tag = '__mongodb_http_test_' + [Guid]::NewGuid().ToString('N')
function Check($condition, [string]$label) {
    if (!$condition) { throw "FAIL: $label" }
    $script:checks++; Write-Output "PASS: $label"
}
function New-Client {
    $handler = [Net.Http.HttpClientHandler]::new()
    $handler.UseCookies = $true; $handler.CookieContainer = [Net.CookieContainer]::new(); $handler.AllowAutoRedirect = $false
    $client = [Net.Http.HttpClient]::new($handler); $client.BaseAddress = $baseUri; $client.Timeout = [TimeSpan]::FromSeconds(45)
    return $client
}
function Request($client, [string]$path, $form = $null) {
    $response = $null
    if ($null -eq $form) { $response = $client.GetAsync($path).GetAwaiter().GetResult() }
    else {
        $fields = [Collections.Generic.Dictionary[string,string]]::new()
        foreach ($key in $form.Keys) { $fields.Add($key, [string]$form[$key]) }
        $content = [Net.Http.FormUrlEncodedContent]::new($fields)
        try { $response = $client.PostAsync($path, $content).GetAwaiter().GetResult() } finally { $content.Dispose() }
    }
    try { return @{ Status = [int]$response.StatusCode; Body = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult() } }
    finally { $response.Dispose() }
}
function Token([string]$html) {
    $match = [regex]::Match($html, '<input[^>]*name="__RequestVerificationToken"[^>]*value="([^"]+)"')
    if (!$match.Success) { throw 'No MVC anti-forgery token found.' }
    return [Net.WebUtility]::HtmlDecode($match.Groups[1].Value)
}
function Json($response) { return ConvertFrom-Json -InputObject $response.Body }
$owner = New-Client
$other = New-Client
try {
    $homeResponse = Request $owner '/Home/Index'
    Check ($homeResponse.Status -eq 200) 'home renders with existing SQL data'
    $match = [regex]::Match($homeResponse.Body, '/SanPham/ChiTietSP/(\d+)')
    if (!$match.Success) { throw 'No visible SQL product link found.' }
    $productId = [int]$match.Groups[1].Value
    $path = '/SanPham/ChiTietSP/' + $productId
    $detail = Request $owner $path
    Check ($detail.Status -eq 200 -and $detail.Body.Contains('id="productFeedback"')) 'product detail renders Mongo feedback panel'
    $decodedDetail = [Net.WebUtility]::HtmlDecode($detail.Body)
    foreach ($label in @('Viết đánh giá', 'Đánh giá sản phẩm', 'Họ tên', 'Nội dung đánh giá', 'Bình luận')) {
        Check ($decodedDetail.Contains($label)) ("Razor renders Vietnamese label correctly: " + $label)
    }
    Check (!$decodedDetail.Contains('Tạm thời chưa tải được đánh giá và bình luận.')) 'SQL-to-Mongo legacy import succeeds on actual product'
    Check ($detail.Body.Contains('id="submitReviewForm"') -and $detail.Body.Contains('id="feedbackCommentForm"')) 'legacy review form and new comment form present'
    $csrf = Token $detail.Body
    $otherPage = Request $other $path
    $otherCsrf = Token $otherPage.Body
    $before = Json (Request $owner ('/ProductFeedback/Reviews?ProductId=' + $productId))
    Check ($before.success -eq $true) 'review list endpoint succeeds'
    $baseCount = $before.statistics.ReviewCount
    $baseRated = $before.statistics.RatedReviewCount
    $baseWeighted = 0
    foreach ($star in 1..5) { $baseWeighted += $star * $before.statistics.RatingCounts."$star" }

    $withoutCsrf = Request $owner '/ProductFeedback/CreateComment' @{ productId=$productId; content=$tag; authorName='HTTP test' }
    Check ($withoutCsrf.Status -ne 200) 'HTTP POST without anti-forgery token rejected'
    $created = Request $owner '/SanPham/ThemDanhGia' @{ __RequestVerificationToken=$csrf; sanPhamId=$productId; sao=5; noiDung=$tag; tenNguoiGui='HTTP test'; email='' }
    $review = Json $created
    Check ($created.Status -eq 200 -and $review.success -and $review.review.id -match '^[a-f0-9]{24}$') 'legacy create route stores Mongo ObjectId review'
    $reviewId = $review.review.id
    $attack = Request $other '/ProductFeedback/UpdateReview' @{ __RequestVerificationToken=$otherCsrf; id=$reviewId; content='not owner'; rating=1 }
    Check ($attack.Status -eq 403) 'different browser cannot edit guest review over HTTP'
    $updated = Request $owner '/ProductFeedback/UpdateReview' @{ __RequestVerificationToken=$csrf; id=$reviewId; content=($tag+' updated'); rating=4 }
    Check ($updated.Status -eq 200 -and (Json $updated).success) 'guest owner edits review over HTTP'
    $query = '/ProductFeedback/Reviews?ProductId=' + $productId + '&Search=' + [Uri]::EscapeDataString($tag) + '&Rating=4&Sort=rating_desc&PageSize=1'
    $listResponse = Request $owner $query
    $list = Json $listResponse
    Check ($list.page.Total -eq 1 -and $list.page.Items[0].Id -eq $reviewId) 'HTTP search/rating/sort/pagination returns edited review'
    Check (!$listResponse.Body.Contains('GuestOwnerHash') -and !$listResponse.Body.Contains('guestOwnerHash') -and !$listResponse.Body.Contains('"Email"')) 'public HTTP JSON excludes ownership secret and email'
    $expectedAverage = [Math]::Round(($baseWeighted+4.0)/($baseRated+1),1)
    Check ($list.statistics.ReviewCount -eq $baseCount+1 -and $list.statistics.AverageRating -eq $expectedAverage) 'actual product Mongo statistics include updated review'

    $commentResponse = Request $owner '/ProductFeedback/CreateComment' @{ __RequestVerificationToken=$csrf; productId=$productId; content=$tag; authorName='HTTP test'; email='' }
    $comment = Json $commentResponse
    Check ($commentResponse.Status -eq 200 -and $comment.success) 'create comment over HTTP'
    $commentId = $comment.item.Id
    $commentUpdate = Request $owner '/ProductFeedback/UpdateComment' @{ __RequestVerificationToken=$csrf; id=$commentId; content=($tag+' comment updated') }
    Check ($commentUpdate.Status -eq 200 -and (Json $commentUpdate).success) 'edit comment over HTTP'
    $commentAttack = Request $other '/ProductFeedback/DeleteComment' @{ __RequestVerificationToken=$otherCsrf; id=$commentId }
    Check ($commentAttack.Status -eq 403) 'different browser cannot delete guest comment'
    $commentList = Json (Request $owner ('/ProductFeedback/Comments?ProductId='+$productId+'&Search='+[Uri]::EscapeDataString($tag)+'&Sort=oldest'))
    Check ($commentList.page.Total -eq 1 -and $commentList.page.Items[0].Content -eq $tag+' comment updated') 'comment search and time sort over HTTP'
    $invalidProduct = Request $owner '/ProductFeedback/CreateComment' @{ __RequestVerificationToken=$csrf; productId=2147483647; content=$tag; authorName='HTTP test' }
    Check ($invalidProduct.Status -eq 404) 'nonexistent SQL product rejected over HTTP'
    $invalidRating = Request $owner '/ProductFeedback/CreateReview' @{ __RequestVerificationToken=$csrf; productId=$productId; content=$tag; authorName='HTTP test'; rating=0 }
    Check ($invalidRating.Status -eq 400) 'invalid star count rejected over HTTP'
    $bulk = Request $owner '/ProductFeedback/ImportLegacyReviews' @{ __RequestVerificationToken=$csrf }
    Check ($bulk.Status -eq 403) 'anonymous bulk migration rejected over HTTP'
    $global = Request $owner '/ProductFeedback/Statistics'
    Check ($global.Status -eq 403) 'anonymous global statistics rejected'
    $manage = Request $owner '/ProductFeedback/Manage'
    Check ($manage.Status -eq 302) 'anonymous management redirects to login'

    $deleteReview = Request $owner '/ProductFeedback/DeleteReview' @{ __RequestVerificationToken=$csrf; id=$reviewId }
    Check ($deleteReview.Status -eq 200 -and (Json $deleteReview).success) 'delete review over HTTP'
    $deleteComment = Request $owner '/ProductFeedback/DeleteComment' @{ __RequestVerificationToken=$csrf; id=$commentId }
    Check ($deleteComment.Status -eq 200 -and (Json $deleteComment).success) 'delete comment over HTTP'
    $after = Json (Request $owner ('/ProductFeedback/Reviews?ProductId='+$productId+'&Search='+[Uri]::EscapeDataString($tag)))
    Check ($after.page.Total -eq 0 -and $after.statistics.ReviewCount -eq $baseCount) 'deleted review excluded; statistics return to baseline'
    $oldList = Json (Request $owner ('/SanPham/LayDanhGia?sanPhamId='+$productId+'&page=1&pageSize=5'))
    Check ($oldList.success -and $oldList.totalReviews -eq $baseCount) 'legacy list route contract preserved'
    $products = Request $owner '/SanPham/Index'
    Check ($products.Status -eq 200) 'existing product listing renders'
    $search = Request $owner '/Search/Index?q=iphone'
    Check ($search.Status -eq 200) 'existing SQL product search renders'
    Check ((Request $owner '/GioHang/Index').Status -eq 302) 'existing guest cart login requirement preserved'
    Check ((Request $owner '/ThanhToan/Index').Status -eq 302) 'existing checkout login requirement preserved'
    $cart = Json (Request $owner '/GioHang/AddToCart' @{ productId=$productId; quantity=1 })
    Check ($cart.success -eq $false -and $cart.requireLogin) 'cart AJAX login contract preserved'
    Write-Output "SUCCESS: $script:checks HTTP assertions; isolated MongoDB database=$database; SQL product=$productId."
}
finally { $owner.Dispose(); $other.Dispose() }
