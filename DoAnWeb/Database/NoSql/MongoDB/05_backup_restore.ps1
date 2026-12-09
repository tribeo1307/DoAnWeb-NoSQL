# 05_backup_restore.ps1 - Import/export và backup/restore MongoDB (minh chứng mục 5.6).
# Cần MongoDB Database Tools (mongodump, mongorestore, mongoexport, mongoimport) và mongosh trong PATH:
#   https://www.mongodb.com/try/download/database-tools
# Chạy: powershell -ExecutionPolicy Bypass -File .\05_backup_restore.ps1
# Kịch bản: đếm -> backup -> xóa collection -> đếm lại (0) -> restore -> đếm lại (bằng ban đầu).
param(
    [string]$Uri = 'mongodb://127.0.0.1:27017',
    [string]$Database = 'DoAnWebFeedback',
    [string]$OutDir = (Join-Path $PSScriptRoot 'backup')
)
$ErrorActionPreference = 'Stop'
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$dumpDir = Join-Path $OutDir "dump-$stamp"
$null = New-Item -ItemType Directory -Force -Path $OutDir

function Count([string]$coll) {
    (& mongosh "$Uri/$Database" --quiet --eval "db.$coll.countDocuments()").Trim()
}

Write-Host '1) Số document trước khi backup' -ForegroundColor Cyan
$before = @{ reviews = Count 'product_reviews'; comments = Count 'product_comments' }
$before

Write-Host '2) Backup bằng mongodump (BSON, nén gzip)' -ForegroundColor Cyan
& mongodump --uri="$Uri" --db=$Database --gzip --out="$dumpDir"
if ($LASTEXITCODE -ne 0) { throw 'mongodump thất bại' }

Write-Host '3) Export JSON bằng mongoexport (dùng cho báo cáo / import sang máy khác)' -ForegroundColor Cyan
& mongoexport --uri="$Uri" --db=$Database --collection=product_reviews --jsonArray --pretty --out=(Join-Path $OutDir "product_reviews-$stamp.json")
& mongoexport --uri="$Uri" --db=$Database --collection=product_comments --type=csv --fields=productId,customerId,authorName,content,createdAt --out=(Join-Path $OutDir "product_comments-$stamp.csv")

Write-Host '4) Giả lập sự cố: xóa collection product_reviews' -ForegroundColor Yellow
& mongosh "$Uri/$Database" --quiet --eval 'db.product_reviews.drop()'
Write-Host ("   product_reviews sau khi xóa: " + (Count 'product_reviews'))

Write-Host '5) Restore bằng mongorestore (chỉ collection bị mất)' -ForegroundColor Cyan
& mongorestore --uri="$Uri" --gzip --nsInclude="$Database.product_reviews" "$dumpDir"
if ($LASTEXITCODE -ne 0) { throw 'mongorestore thất bại' }

Write-Host '6) Đếm lại sau khi restore' -ForegroundColor Cyan
$after = @{ reviews = Count 'product_reviews'; comments = Count 'product_comments' }
$after
if ($after.reviews -eq $before.reviews) { Write-Host 'KHÔI PHỤC THÀNH CÔNG - số document khớp.' -ForegroundColor Green }
else { Write-Host 'Số document không khớp!' -ForegroundColor Red }

# Import JSON (ví dụ nạp lại file export vào collection khác để đối chiếu):
#   mongoimport --uri="$Uri" --db=$Database --collection=product_reviews_import --jsonArray --file=backup\product_reviews-<stamp>.json
Write-Host "Backup nằm tại: $dumpDir"
