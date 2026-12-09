#!/bin/sh
set -eu
CASSANDRA_ROOT=/opt/doanweb-cassandra
if [ ! -f "$CASSANDRA_ROOT/bin/cassandra" ]; then
    echo "Cassandra is not installed in the dedicated DoAnWebCassandra WSL distribution."
    exit 1
fi
if [ -f "$CASSANDRA_ROOT/data/cassandra.pid" ] && grep -q 'org.apache.cassandra.service.CassandraDaemon' "/proc/$(cat "$CASSANDRA_ROOT/data/cassandra.pid")/cmdline" 2>/dev/null; then
    echo "Cassandra is already running."
    exit 0
fi
python3 - <<'PY'
from pathlib import Path
import re
root = Path('/opt/doanweb-cassandra')
source = (root/'conf/cassandra.yaml').read_text()
settings = {
    'cluster_name': "'DoAnWebLocal'", 'num_tokens': '1', 'allocate_tokens_for_local_replication_factor': '1',
    'listen_address': '127.0.0.1', 'rpc_address': '127.0.0.1', 'endpoint_snitch': 'GossipingPropertyFileSnitch',
    'concurrent_reads': '2', 'concurrent_writes': '2', 'concurrent_counter_writes': '2',
    'concurrent_materialized_view_writes': '1', 'key_cache_size': '16MiB', 'counter_cache_size': '4MiB',
    'index_summary_capacity': '16MiB', 'commitlog_segment_size': '8MiB', 'commitlog_disk_access_mode': 'mmap',
}
for key, value in settings.items():
    source = re.sub(r'^' + re.escape(key) + r':.*$', key + ': ' + value, source, flags=re.M)
source += '''
data_file_directories:
  - /opt/doanweb-cassandra/data/data
commitlog_directory: /opt/doanweb-cassandra/data/commitlog
saved_caches_directory: /opt/doanweb-cassandra/data/saved_caches
hints_directory: /opt/doanweb-cassandra/data/hints
memtable_heap_space: 64MiB
memtable_offheap_space: 64MiB
file_cache_size: 32MiB
disk_access_mode: standard
'''
(root/'conf/cassandra.yaml.original').write_text((root/'conf/cassandra.yaml').read_text()) if not (root/'conf/cassandra.yaml.original').exists() else None
(root/'conf/cassandra-local.yaml').write_text(source)
rack = root/'conf/cassandra-rackdc.properties'
rack.write_text(rack.read_text().replace('dc=dc1', 'dc=datacenter1'))
jvm = root/'conf/jvm-server.options'
options = jvm.read_text()
if '-XX:ActiveProcessorCount=2' not in options:
    jvm.write_text(options + '\n-XX:ActiveProcessorCount=2\n-XX:MaxDirectMemorySize=256m\n-XX:+ExitOnOutOfMemoryError\n')
PY
mkdir -p "$CASSANDRA_ROOT/data/data" "$CASSANDRA_ROOT/data/commitlog" "$CASSANDRA_ROOT/data/saved_caches" "$CASSANDRA_ROOT/data/hints" "$CASSANDRA_ROOT/logs"
if ! id cassandra >/dev/null 2>&1; then useradd --system --home "$CASSANDRA_ROOT" --shell /usr/sbin/nologin cassandra; fi
chown -R cassandra:cassandra "$CASSANDRA_ROOT"
exec runuser -u cassandra -- env MAX_HEAP_SIZE=768M JVM_EXTRA_OPTS="-Dcassandra.config=file:///opt/doanweb-cassandra/conf/cassandra-local.yaml -Dcassandra.skip_wait_for_gossip_to_settle=0" \
    "$CASSANDRA_ROOT/bin/cassandra" -f -p "$CASSANDRA_ROOT/data/cassandra.pid"
