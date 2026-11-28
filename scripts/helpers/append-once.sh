# append_once LINE FILE
# Appends LINE to FILE only if FILE does not already contain that exact line,
# so re-running setup does not duplicate entries in dotfiles.
append_once() {
  local line="$1"
  local file="$2"
  touch "$file"
  grep -qxF -- "$line" "$file" || echo "$line" >> "$file"
}
