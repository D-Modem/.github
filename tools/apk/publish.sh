#!/bin/sh
# publish.sh - add new packages to the published apk repository of one
# Alpine branch, remove old ones, and sign a new index.
#
# Usage: publish.sh REPO
#
# Run it in a container of the same Alpine branch, so that the index has
# the format that the apk of this branch reads. The repository must be
# at /work, with this folder at /work/.ci/tools/apk. The script reads:
#   /work/out/apk/<arch>/*.apk          the new packages (from build.sh)
#   /work/site/<branch>/REPO/<arch>/    the published repository
# and writes the result to the published repository.
#
# Environment:
#   APK_BUILD_PRIVATE_KEY  The private signing key (PEM text). Required.
#   ABUILD_KEY_NAME        The name of the key (default d-modem-alpine).
#   KEEP                   How many versions of each package to keep
#                          (default 3), so that a user can go back.
set -eu

WORK=/work
repo=${1:?usage: publish.sh REPO}
KEEP=${KEEP:-3}
keyname=${ABUILD_KEY_NAME:-d-modem-alpine}

case "$(cat /etc/alpine-release)" in
	*_alpha*) branch=edge ;;
	*) branch=v$(cut -d. -f1,2 /etc/alpine-release) ;;
esac

# pkginfo - print one field of the .PKGINFO of an .apk file.
#   $1: the .apk file.  $2: the field, for example pkgname.
pkginfo() {
	tar -xzOf "$1" .PKGINFO 2>/dev/null | sed -n "s/^$2 = //p" | head -n1
}

# prune - keep the newest $KEEP versions of each package in a folder.
#   $1: the folder.
prune() {
	local dir=$1 name
	for name in $(for f in "$dir"/*.apk; do pkginfo "$f" pkgname; done | sort -u); do
		for f in "$dir"/*.apk; do
			[ "$(pkginfo "$f" pkgname)" = "$name" ] && printf '%s %s\n' "$(pkginfo "$f" pkgver)" "$f"
		done | sort -rV | tail -n +$((KEEP + 1)) | while read -r _ver file; do
			echo "publish.sh: removing old $(basename "$file")"
			rm -f "$file"
		done
	done
}

[ -n "${APK_BUILD_PRIVATE_KEY:-}" ] || { echo "APK_BUILD_PRIVATE_KEY is not set" >&2; exit 1; }
apk add --quiet abuild openssl
mkdir -p /root/.abuild
printf '%s\n' "$APK_BUILD_PRIVATE_KEY" > /root/.abuild/"$keyname"
chmod 600 /root/.abuild/"$keyname"
# "apk index" checks the package signatures.
cp "$WORK"/.ci/tools/apk/keys/"$keyname".pub /etc/apk/keys/

for new in "$WORK"/out/apk/*/; do
	arch=$(basename "$new")
	dest=$WORK/site/$branch/$repo/$arch
	echo "publish.sh: $branch/$repo/$arch"
	mkdir -p "$dest"
	cp "$new"/*.apk "$dest"/
	# A package that another key signed cannot stay: apk would not trust it.
	for f in "$dest"/*.apk; do
		tar -tzf "$f" 2>/dev/null | grep -qxF ".SIGN.RSA.$keyname.pub" || {
			echo "publish.sh: removing $(basename "$f"): not signed with $keyname"
			rm -f "$f"
		}
	done
	prune "$dest"
	rm -f "$dest"/APKINDEX.tar.gz
	apk index --quiet --no-warnings --rewrite-arch "$arch" \
		--description "D-Modem $repo $branch $(date -u +%Y-%m-%d)" \
		-o "$dest"/APKINDEX.tar.gz "$dest"/*.apk
	abuild-sign -k /root/.abuild/"$keyname" "$dest"/APKINDEX.tar.gz
done
