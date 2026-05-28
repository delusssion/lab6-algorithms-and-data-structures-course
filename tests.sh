#!/bin/bash

SCRIPT="./task24.sh"
PASS=0
FAIL=0

check() {
    local name="$1" result="$2" expected="$3"
    if [ "$result" = "$expected" ]; then
        echo "PASS: $name"
        PASS=$((PASS + 1))
    else
        echo "FAIL: $name"
        echo "  Ожидалось: [$expected]"
        echo "  Получено:  [$result]"
        FAIL=$((FAIL + 1))
    fi
}

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

if stat --version 2>/dev/null | grep -q GNU; then
    BS=$(stat --file-system --format='%S' "$TMPDIR")
else
    BS=$(stat -f %k "$TMPDIR")
fi

OUTPUT="$TMPDIR/result.txt"

dd if=/dev/zero of="$TMPDIR/good1.txt" bs="$BS" count=1 2>/dev/null && chmod 644 "$TMPDIR/good1.txt"
dd if=/dev/zero of="$TMPDIR/good2.txt" bs="$BS" count=2 2>/dev/null && chmod 644 "$TMPDIR/good2.txt"
dd if=/dev/zero of="$TMPDIR/exec.txt"  bs="$BS" count=1 2>/dev/null && chmod 755 "$TMPDIR/exec.txt"
dd if=/dev/zero of="$TMPDIR/odd.txt"   bs=1 count=$((BS + 1)) 2>/dev/null && chmod 644 "$TMPDIR/odd.txt"
dd if=/dev/zero of="$TMPDIR/other.log" bs="$BS" count=1 2>/dev/null && chmod 644 "$TMPDIR/other.log"

"$SCRIPT" txt "$OUTPUT" "$TMPDIR"
found=$(awk '{print $1}' "$OUTPUT" | while IFS= read -r f; do basename "$f"; done | sort | tr '\n' ' ' | sed 's/ $//')
check "находит_подходящие_файлы" "$found" "good1.txt good2.txt"

"$SCRIPT" txt "$OUTPUT" "$TMPDIR"
sizes=$(awk '{print $2}' "$OUTPUT" | sort -n | tr '\n' ' ' | sed 's/ $//')
check "правильные_размеры" "$sizes" "$BS $((BS * 2))"

"$SCRIPT" txt "$OUTPUT" "$TMPDIR"
has_exec=$(awk '{print $1}' "$OUTPUT" | while IFS= read -r f; do basename "$f"; done | grep -c "exec" || true)
check "исполняемые_исключены" "$has_exec" "0"

"$SCRIPT" txt "$OUTPUT" "$TMPDIR"
has_odd=$(awk '{print $1}' "$OUTPUT" | while IFS= read -r f; do basename "$f"; done | grep -c "odd" || true)
check "некратные_исключены" "$has_odd" "0"

"$SCRIPT" txt "$OUTPUT" "/nonexistent_dir_$$" 2>/dev/null
check "несуществующий_каталог" "$?" "1"

echo ""
echo "Итого: $PASS прошло, $FAIL провалено"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
