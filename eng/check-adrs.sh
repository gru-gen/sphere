#!/usr/bin/env bash
# Fitness function FF-001 (ADR-0001): every ADR follows the template and the index
# agrees with the files. Runs in CI. Exit code 1 lists
# every problem found; 0 prints a one-line summary.
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ADR_DIR="$ROOT/docs/adr"
INDEX="$ADR_DIR/README.md"
problems=0
checked=0

fail() { printf 'ADR check: %s\n' "$1" >&2; problems=$((problems + 1)); }

# region: file-checks
check_file() {
  local file="$1" name number title_number status
  name="$(basename "$file")"
  number="${name%%-*}"

  title_number="$(sed -n '1s/^# ADR-\([0-9]\{4\}\): .\{1,\}$/\1/p' "$file")"
  [ "$title_number" = "$number" ] \
    || fail "$name: first line must be '# ADR-$number: <title>'"

  status="$(sed -n 's/^- \*\*Status:\*\* \(.*\)$/\1/p' "$file" | head -n 1)"
  case "$status" in
    Proposed|Accepted|Deprecated) ;;
    "Superseded by ADR-"[0-9][0-9][0-9][0-9]) ;;
    *) fail "$name: Status '${status:-none}' is not one of the four allowed values" ;;
  esac
  grep -Eq '^- \*\*Date:\*\* [0-9]{4}-[0-9]{2}-[0-9]{2}$' "$file" \
    || fail "$name: Date must be YYYY-MM-DD"
  grep -Eq '^- \*\*Deciders:\*\* .+' "$file" \
    || fail "$name: Deciders is missing"
  grep -Eq '^- \*\*Reversibility:\*\* (one-way|two-way) door' "$file" \
    || fail "$name: Reversibility must start with 'one-way door' or 'two-way door'"

  local section
  for section in "Context" "Decision" "Consequences" "Revisit when" \
                 "Fitness functions" "Alternatives considered"; do
    grep -Fxq "## $section" "$file" || fail "$name: section '## $section' is missing"
  done
  # The two sections that make a decision checkable must not be empty.
  for section in "Revisit when" "Fitness functions"; do
    if grep -Fxq "## $section" "$file"; then
      body="$(awk -v s="## $section" \
        '$0 == s {on=1; next} /^## / {on=0} on && NF {print}' "$file")"
      [ -n "$body" ] || fail "$name: section '## $section' is empty"
    fi
  done

  # The index must list the file with the same status (first word of the status).
  local index_row
  index_row="$(grep -F "[$number]($name)" "$INDEX" | head -n 1)"
  if [ -z "$index_row" ]; then
    fail "$name: not listed in docs/adr/README.md"
  else
    local file_status index_status
    file_status="${status%% *}"
    index_status="$(printf '%s\n' "$index_row" \
      | awk -F'|' '{gsub(/^ +| +$/, "", $4); print $4}')"
    [ "${index_status%% *}" = "$file_status" ] \
      || fail "$name: status '$file_status' in the file, '$index_status' in the index"
  fi
}
# endregion

# region: run
[ -f "$INDEX" ] || { fail "docs/adr/README.md is missing"; exit 1; }

previous=""
for file in "$ADR_DIR"/[0-9][0-9][0-9][0-9]-*.md; do
  name="$(basename "$file")"
  [ "$name" = "0000-template.md" ] && continue
  number="${name%%-*}"
  [ "$number" = "$previous" ] && fail "$name: number $number is used twice"
  previous="$number"
  check_file "$file"
  checked=$((checked + 1))
done

# Every index row must point to an existing file.
while IFS= read -r target; do
  [ -f "$ADR_DIR/$target" ] || fail "README.md links to $target, which does not exist"
done < <(sed -n 's/^| \[[0-9]\{4\}\](\([^)]*\)) |.*/\1/p' "$INDEX")

if [ "$problems" -gt 0 ]; then
  printf 'ADR check: %d problem(s) in %d file(s)\n' "$problems" "$checked" >&2
  exit 1
fi
printf 'ADR check: %d ADR(s) OK, index complete\n' "$checked"
# endregion
