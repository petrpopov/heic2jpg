#!/bin/zsh
set -u

ROOT_DIR="${0:A:h:h}"
TMP_ROOT="$(mktemp -d)"
FAKE_BIN="$TMP_ROOT/fake-bin"
LOG_FILE="$TMP_ROOT/sips.log"
mkdir -p "$FAKE_BIN"

cleanup() {
  rm -rf "$TMP_ROOT"
}
trap cleanup EXIT

cat > "$FAKE_BIN/sips" <<'EOS'
#!/bin/zsh
set -eu
log_file="${FAKE_SIPS_LOG:?FAKE_SIPS_LOG is required}"
input=""
output=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --out)
      shift
      output="$1"
      ;;
    *)
      input="$1"
      ;;
  esac
  shift || true
done
if [[ -z "$input" || -z "$output" ]]; then
  echo "fake sips: missing input or output" >&2
  exit 2
fi
printf '%s -> %s\n' "$input" "$output" >> "$log_file"
mkdir -p "${output:h}"
printf 'jpg:%s\n' "${input:t}" > "$output"
EOS
chmod +x "$FAKE_BIN/sips"

export PATH="$FAKE_BIN:$PATH"
export SIPS_BIN="$FAKE_BIN/sips"
export FAKE_SIPS_LOG="$LOG_FILE"

failures=0
assert_file_exists() {
  local file_path="$1"
  if [[ ! -f "$file_path" ]]; then
    echo "FAIL: expected file to exist: $file_path" >&2
    failures=$((failures + 1))
  fi
}
assert_file_missing() {
  local file_path="$1"
  if [[ -e "$file_path" ]]; then
    echo "FAIL: expected path to be missing: $file_path" >&2
    failures=$((failures + 1))
  fi
}
assert_contains() {
  local file_path="$1" expected="$2"
  if ! grep -Fq "$expected" "$file_path" 2>/dev/null; then
    echo "FAIL: expected $file_path to contain: $expected" >&2
    failures=$((failures + 1))
  fi
}

run_case() {
  local name="$1"
  shift
  echo "Running: $name"
  "$@"
}

test_converts_here() {
  local dir="$TMP_ROOT/here"
  mkdir -p "$dir"
  printf 'heic' > "$dir/photo.HEIC"
  "$ROOT_DIR/bin/heic2jpg-here.zsh" "$dir/photo.HEIC"
  assert_file_exists "$dir/photo.jpg"
  assert_contains "$dir/photo.jpg" "jpg:photo.HEIC"
}

test_converts_to_jpg_folder() {
  local dir="$TMP_ROOT/folder"
  mkdir -p "$dir"
  printf 'heic' > "$dir/holiday.heic"
  "$ROOT_DIR/bin/heic2jpg-folder.zsh" "$dir/holiday.heic"
  assert_file_exists "$dir/jpg/holiday.jpg"
  assert_contains "$dir/jpg/holiday.jpg" "jpg:holiday.heic"
}

test_avoids_overwrite() {
  local dir="$TMP_ROOT/collision"
  mkdir -p "$dir"
  printf 'heic' > "$dir/photo.heic"
  printf 'existing' > "$dir/photo.jpg"
  "$ROOT_DIR/bin/heic2jpg-here.zsh" "$dir/photo.heic"
  assert_file_exists "$dir/photo_1.jpg"
}

test_skips_non_heic() {
  local dir="$TMP_ROOT/skip"
  mkdir -p "$dir"
  printf 'png' > "$dir/image.png"
  : > "$LOG_FILE"
  "$ROOT_DIR/bin/heic2jpg-here.zsh" "$dir/image.png"
  assert_file_missing "$dir/image.jpg"
  if [[ -s "$LOG_FILE" ]]; then
    echo "FAIL: fake sips should not have been called for non-HEIC" >&2
    failures=$((failures + 1))
  fi
}

run_case "convert HEIC beside original" test_converts_here
run_case "convert HEIC into jpg subfolder" test_converts_to_jpg_folder
run_case "avoid overwriting existing JPG" test_avoids_overwrite
run_case "skip non-HEIC selections" test_skips_non_heic

if [[ "$failures" -ne 0 ]]; then
  echo "$failures test(s) failed" >&2
  exit 1
fi

echo "All tests passed"
