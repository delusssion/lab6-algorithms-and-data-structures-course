#!/bin/bash

usage() {
    cat >&2 <<EOF
Использование: $0 <суффикс> <файл_вывода> [каталог]
EOF
    exit 1
}

[ $# -lt 2 ] && usage

SUFFIX="$1"
OUTPUT="$2"
DIR="${3:-.}"

if [ ! -d "$DIR" ]; then
    echo "Ошибка: '$DIR' не является каталогом" >&2
    exit 1
fi

if stat --version 2>/dev/null | grep -q GNU; then
    block_size() { stat --file-system --format='%S' "$1"; }
    file_size()  { stat --format='%s' "$1"; }
else
    block_size() { stat -f %k "$1"; }
    file_size()  { stat -f %z "$1"; }
fi

BLOCK_SIZE=$(block_size "$DIR")

> "$OUTPUT"

while IFS= read -r -d '' file; do
    size=$(file_size "$file")
    if [ "$((size % BLOCK_SIZE))" -eq 0 ]; then
        echo "$file $size" >> "$OUTPUT"
    fi
done < <(find "$DIR" -maxdepth 1 -name "*.$SUFFIX" -type f \
    ! -perm -0100 ! -perm -0010 ! -perm -0001 -print0)
