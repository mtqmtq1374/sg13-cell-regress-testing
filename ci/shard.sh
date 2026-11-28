#!/bin/bash
# args: bundle shard_index shard_count. Runs every job whose index % count == shard.
set -e
B="$1"; S="$2"; N="$3"
W=$(mktemp -d); export PDK_ROOT=~/tc/p PDK=ihp-sg13g2
M=$PDK_ROOT/$PDK/libs.tech/ngspice
openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -pass env:K -in "$B" | tar -xz -C "$W"
cd "$W"
cat > si <<EOS
set num_threads=1
setcs sourcepath = ( \$sourcepath $M/models )
osdi '$M/osdi/psp103.osdi'
osdi '$M/osdi/psp103_nqs.osdi'
osdi '$M/osdi/r3_cmc.osdi'
osdi '$M/osdi/mosvar.osdi'
osdi '$M/osdi/cap_cmomi.osdi'
osdi '$M/osdi/cap_cmomf.osdi'
EOS
ls -d j/*/ | sort | awk -v s="$S" -v n="$N" 'NR%n==s' > mine
run1() { d="$1"; cp si "$d/.spiceinit"; (cd "$d" && timeout 20000 bash run.sh > log.txt 2>&1; echo $? > rc); }
export -f run1
xargs -a mine -P "$(nproc)" -I{} bash -c 'run1 {}' >/dev/null 2>&1 || true
xargs -a mine -I{} find {} -type f -size -300k ! -name "*.cir" ! -name ".spiceinit" ! -name "*.py" | tar -czf res.tgz -T -
openssl enc -aes-256-cbc -pbkdf2 -iter 200000 -pass env:K -in res.tgz -out "$GITHUB_WORKSPACE/out.bin"
rm -rf "$W"
