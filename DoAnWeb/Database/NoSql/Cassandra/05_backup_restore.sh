#!/bin/sh
# 05_backup_restore.sh - Backup / restore Cassandra (minh chứng mục 5.6). Chạy BÊN TRONG distro WSL DoAnWebCassandra:
#   wsl --distribution DoAnWebCassandra --user root --exec sh /mnt/c/<đường dẫn>/05_backup_restore.sh [demo|backup]
#
#  backup : nodetool snapshot (sao lưu vật lý SSTable) + COPY TO (xuất CSV từng bảng)
#  demo   : backup -> xóa 1 partition (customer:4, tháng 9) -> đếm (0) -> COPY FROM nạp lại -> đếm lại
#
# Khôi phục toàn bộ từ snapshot (khi mất cả bảng), cho 1 bảng <t>:
#   cqlsh -e "TRUNCATE doanweb_history.<t>;"
#   nodetool import doanweb_history <t> $DATA/doanweb_history/<t>-*/snapshots/<tag>
set -eu
ROOT=/opt/doanweb-cassandra
CQLSH="$ROOT/bin/cqlsh 127.0.0.1 9042"
NODETOOL="$ROOT/bin/nodetool"
KS=doanweb_history
TAG="backup-$(date +%Y%m%d-%H%M%S)"
OUT="${OUT_DIR:-$ROOT/backup/$TAG}"
TABLES="user_actions_by_user_month user_actions_by_type_month product_views_by_user_month search_history_by_user_month"
COLS="actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, search_term, result_count, quantity, resource_id, route"

count_c1() {
  $CQLSH -e "SELECT count(*) FROM $KS.user_actions_by_user_month WHERE actor_id='customer:4' AND month_bucket=202609;" | grep -E '^ *[0-9]+ *$' | head -1 | tr -d ' '
}

backup() {
  mkdir -p "$OUT"
  echo "1) Ghi memtable xuống đĩa và tạo snapshot '$TAG'"
  $NODETOOL flush $KS
  $NODETOOL snapshot -t "$TAG" $KS
  $NODETOOL listsnapshots | grep "$TAG" || true
  echo "2) Xuất CSV từng bảng bằng COPY TO -> $OUT"
  for t in $TABLES; do
    $CQLSH -e "COPY $KS.$t ($COLS) TO '$OUT/$t.csv' WITH HEADER = true;"
  done
  ls -l "$OUT"
}

case "${1:-demo}" in
  backup) backup ;;
  demo)
    echo "Số hoạt động của customer:4 tháng 09/2026 trước backup: $(count_c1)"
    backup
    echo "3) Giả lập mất dữ liệu: xóa cả partition (customer:4, 202609)"
    $CQLSH -e "DELETE FROM $KS.user_actions_by_user_month WHERE actor_id='customer:4' AND month_bucket=202609;"
    echo "   Sau khi xóa: $(count_c1)"
    echo "4) Khôi phục bằng COPY FROM từ file CSV"
    $CQLSH -e "COPY $KS.user_actions_by_user_month ($COLS) FROM '$OUT/user_actions_by_user_month.csv' WITH HEADER = true;"
    echo "5) Sau khi khôi phục: $(count_c1)"
    ;;
  *) echo "Dùng: $0 [demo|backup]"; exit 1 ;;
esac
