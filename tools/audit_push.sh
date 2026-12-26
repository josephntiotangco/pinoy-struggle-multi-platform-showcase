#!/usr/bin/env bash
#JT-2026/12/26 - stop secrets, private files and console material before they reach github
#
#   bash tools/audit_push.sh --staged   files added so far. Use it before a commit.
#   bash tools/audit_push.sh            every commit that is not on GitHub yet
#
# The pre-push hook runs it with --hook. It names files, but never prints a secret it finds.
# Optional: put one confidential word per line in .git/nda_words.txt. Git never uploads that file.
set -u
export LC_ALL=C
cd "$(git rev-parse --show-toplevel)" || exit 2

mode="${1:-}"
max_bytes=$((50 * 1024 * 1024))
work="$(mktemp -d)" || exit 2
trap 'rm -rf "$work"' EXIT
: > "$work/problems"

BAD_PATHS='(^|/)(\.godot|\.mono|builds?|exports?|console|platform_private|saves|__pycache__|bake_cache|bake_tmp|Nintendo[S]DK|nx_sdk)/'
BAD_PATHS+='|(^|/)(\.env(\..*)?|save\.(json|bak|tmp)|export_credentials\.cfg|google-services\.json|config\.vdf|butler_creds|id_(rsa|ed25519).*)$'
BAD_PATHS+='|(credentials|service-account)[^/]*\.json$'
BAD_PATHS+='|\.(keystore|jks|p12|pfx|pem|key|ppk|apk|aab|pck|exe|nsp|xci|nro|nso|nsz|pkg|xvc|blend[0-9]+)$'
SECRETS='AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{40}|AIza[0-9A-Za-z_-]{35}|xox[abprs]-[0-9A-Za-z-]{10}'
SECRETS+='|sk-[A-Za-z0-9_-]{32}|BEGIN [A-Z ]*PRIVATE KEY|discord(app)?\.com/api/webhooks/[0-9]+'
SECRETS+='|keystore/(debug|release)_password="[^"]+"'
SECRETS+='|([Pp]assword|PASSWORD|[Ss]ecret|SECRET|[Aa]pi_?[Kk]ey|API_KEY|[Aa]ccess_?[Tt]oken|ACCESS_TOKEN)["'"'"']?[[:space:]]*:?[:=][[:space:]]*["'"'"'][^"'"'"' ]{8,}["'"'"']'
CONSOLE='Nintendo[S]DK|#include[[:space:]]*[<"](nn|nvn|sce|xgameruntime)[/._a-zA-Z]|nn::[a-z]+::'
LOCAL_PATHS='[A-Za-z]:[\\/]+Users[\\/]+[A-Za-z0-9]'

# Prints a finding. The file names come from standard input.
report() {
	local list
	list="$(sort -u)"
	[ -z "$list" ] && return 0
	echo
	echo "STOP: $1"
	printf '%s\n' "$list" | head -n 20 | sed 's/^/   /'
	[ "$(printf '%s\n' "$list" | wc -l)" -gt 20 ] && echo "   ... and more"
	# A file, because this runs inside a pipe and a variable would be lost
	echo x >> "$work/problems"
}

# Lists the files whose contents match. Arguments are git grep options.
files_with() {
	[ -s "$work/ids" ] || return 0
	xargs -n 400 git grep -l "$@" < "$work/ids" > "$work/hits"
	# git grep returns 1 when nothing matches, which xargs turns into 123
	case $? in 0 | 1 | 123) ;; *) echo "The content check failed to run." >&2; exit 2 ;; esac
	awk 'NR == FNR { hit[$1] = 1; next } $1 in hit { sub(/^[^ ]+ [^ ]+ /, ""); print }' "$work/hits" "$work/blobs"
}

# Collect the paths, and the id, size and path of every file version that would be uploaded.
: > "$work/messages"
if [ "$mode" = "--staged" ]; then
	git -c core.quotepath=off ls-files > "$work/paths" || exit 2
	git -c core.quotepath=off ls-files -s | sed -E 's/^[0-9]+ ([0-9a-f]+) [0-9]\t/\1 /' > "$work/objects"
else
	args=()
	if [ "$mode" = "--hook" ]; then
		while read -r _ local_id _ remote_id; do
			case "${local_id:-0}" in *[!0]*) ;; *) continue ;; esac
			args+=("$local_id")
			case "$remote_id" in
				*[!0]*) git cat-file -e "$remote_id" 2>/dev/null && args+=("^$remote_id") ;;
			esac
		done
		[ "${#args[@]}" -eq 0 ] && exit 0
		args+=(--not "--remotes=${2:-origin}")
	else
		args=(--branches --tags --not --remotes)
	fi
	git rev-list --objects "${args[@]}" > "$work/objects" || exit 2
	git -c core.quotepath=off log -m --no-renames --name-only --diff-filter=d --format= "${args[@]}" > "$work/paths" || exit 2
	git log --format=%B "${args[@]}" > "$work/messages" || exit 2
fi
sort -u "$work/paths" | sed '/^$/d' > "$work/p" && mv "$work/p" "$work/paths"
git cat-file --batch-check='%(objecttype) %(objectname) %(objectsize) %(rest)' < "$work/objects" \
	| sed -n 's/^blob //p' > "$work/blobs"
cut -d' ' -f1 "$work/blobs" | sort -u > "$work/ids"

# 1. Only known places. This catches files that nobody thought to ban.
grep -vE '^(#|[[:space:]]*$)' .githooks/allowed.txt | tr -d '\r' > "$work/allowed"
[ -s "$work/allowed" ] || { echo "STOP: .githooks/allowed.txt is missing or empty." >&2; exit 2; }
grep -vEf "$work/allowed" "$work/paths" | report "not in .githooks/allowed.txt"

# 2. Files that must never be in Git
grep -iE "$BAD_PATHS" "$work/paths" | grep -vE '(^|/)\.env\.example$' | report "build, save, key or console file"
grep -iE '(^|/)ps_icon\.' "$work/paths" | grep -v '^assets/branding/source/' | report "the PS emblem art is not for public use"

# 3. Contents
files_with -IE -e "$SECRETS" | report "looks like a password or key"
files_with -IE -e "$CONSOLE" | report "looks like console SDK code"
grep -qE -e "$SECRETS|$CONSOLE" "$work/messages" && echo "a commit message" | report "a commit message holds a key or console code"

# 4. Export presets: public platforms only
awk '$3 == "export_presets.cfg" { print $1 }' "$work/blobs" | sort -u | while read -r id; do
	git cat-file blob "$id" | tr -d '\r' | grep '^platform=' | grep -vE '^platform="(Web|Windows Desktop|Linux|Linux/X11|Android)"$'
done | report "export preset for another platform"

# 5. Your own confidential words
words="$(git rev-parse --git-common-dir)/nda_words.txt"
has_words=no
if [ -f "$words" ]; then
	tr -d '\r' < "$words" | sed '/^[[:space:]]*$/d' > "$work/words"
	if [ -s "$work/words" ]; then
		has_words=yes
		{
			files_with -aiF -f "$work/words"
			grep -iFf "$work/words" "$work/paths"
			grep -qiFf "$work/words" "$work/messages" && echo "a commit message"
		} | report "holds a word from .git/nda_words.txt"
	fi
fi

# 6. Large files
awk -v max="$max_bytes" '$2 > max { sub(/^[^ ]+ [^ ]+ /, ""); print }' "$work/blobs" | report "over 50 MB and not in Git LFS"
cut -d' ' -f3- "$work/blobs" | git -c core.quotepath=off check-attr --stdin filter | sed -n 's/: filter: lfs$//p' | sort -u > "$work/lfs"
if [ -s "$work/lfs" ]; then
	files_with -aE -e '^version https://git-lfs' | sort -u > "$work/pointers"
	awk '$2 == 0 { sub(/^[^ ]+ [^ ]+ /, ""); print }' "$work/blobs" >> "$work/pointers"
	sort -u -o "$work/pointers" "$work/pointers"
	comm -23 "$work/lfs" "$work/pointers" | report "should be in Git LFS but is not. Run: git add --renormalize ."
fi

# Worth a look, but not a reason to stop
notes="$(files_with -IE -e "$LOCAL_PATHS" | sort -u)"
if [ -n "$notes" ]; then
	echo
	echo "Note: these files show a folder from someone's PC, which may include a name:"
	printf '%s\n' "$notes" | head -n 10 | sed 's/^/   /'
fi
[ "$has_words" = no ] && echo "Note: no private word list. Add .git/nda_words.txt once you have signed an NDA."

echo
problems="$(wc -l < "$work/problems" | tr -d ' ')"
if [ "$problems" -gt 0 ]; then
	echo "Audit failed: $problems problem(s). Fix them before you push. Do not skip this check with --no-verify."
	exit 1
fi
echo "Audit passed: $(wc -l < "$work/paths" | tr -d ' ') paths and $(wc -l < "$work/ids" | tr -d ' ') file versions checked."
