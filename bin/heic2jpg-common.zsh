#!/bin/zsh

# Shared HEIC-to-JPG conversion helpers for Finder Quick Actions.
# This file is intended to be sourced by wrapper scripts.

heic2jpg_is_heic_file() {
  local input="$1"
  [[ -f "$input" ]] || return 1
  local ext="${input:e:l}"
  [[ "$ext" == "heic" ]] || return 1
}

heic2jpg_unique_output_path() {
  local output_dir="$1"
  local stem="$2"
  local candidate="$output_dir/$stem.jpg"
  local counter=1

  while [[ -e "$candidate" ]]; do
    candidate="$output_dir/${stem}_${counter}.jpg"
    counter=$((counter + 1))
  done

  print -r -- "$candidate"
}

heic2jpg_output_dir_for_mode() {
  local mode="$1"
  local input="$2"
  local source_dir="${input:h}"

  case "$mode" in
    here)
      print -r -- "$source_dir"
      ;;
    folder)
      print -r -- "$source_dir/jpg"
      ;;
    *)
      print -u2 -- "Unknown output mode: $mode"
      return 2
      ;;
  esac
}

heic2jpg_convert_one() {
  local mode="$1"
  local input="$2"

  if ! heic2jpg_is_heic_file "$input"; then
    return 0
  fi

  local output_dir
  output_dir="$(heic2jpg_output_dir_for_mode "$mode" "$input")" || return $?
  mkdir -p "$output_dir" || return $?

  local stem="${input:t:r}"
  local output
  output="$(heic2jpg_unique_output_path "$output_dir" "$stem")" || return $?

  local sips_bin="${SIPS_BIN:-/usr/bin/sips}"
  "$sips_bin" -s format jpeg "$input" --out "$output"
}

heic2jpg_convert_all() {
  local mode="$1"
  shift

  local failures=0
  local item
  for item in "$@"; do
    if ! heic2jpg_convert_one "$mode" "$item"; then
      failures=$((failures + 1))
    fi
  done

  if [[ "$failures" -gt 0 ]]; then
    print -u2 -- "$failures HEIC file(s) failed to convert."
    return 1
  fi

  return 0
}
