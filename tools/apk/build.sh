#!/bin/sh
# build.sh - make the apk packages of one APKBUILD for one arch.
#
# Usage: build.sh PKGDIR NAME=PATH...
#
# Run it in an Alpine container of the target arch, with the repository
# at /work and this folder at /work/.ci/tools/apk. PKGDIR is the folder
# of the APKBUILD and its other source files. Each NAME=PATH is one more
# source file: a program that CI built, or a file of the repository.
# abuild gets the file PATH as the source NAME. All paths are relative
# to /work. The packages go to
# /work/out/apk/<arch>/.
#
# Environment:
#   PKGVER                 The package version, for example 0_git20261223142407.
#                          The APKBUILD reads it. Required.
#   APK_BUILD_PRIVATE_KEY  The private signing key (PEM text). If it is not
#                          set, the script makes a throwaway key: the
#                          packages of a pull request are for the test only.
#   ABUILD_KEY_NAME        The name of the key (default d-modem-alpine).
set -eu

WORK=/work
pkgdir=$WORK/${1:?usage: build.sh PKGDIR NAME=PATH...}
shift
: "${PKGVER:?PKGVER is not set}"
keyname=${ABUILD_KEY_NAME:-d-modem-alpine}
arch=$(apk --print-arch)

apk add --quiet abuild openssl

# abuild does not run as root. The builder user owns a copy of the
# package files.
adduser -D builder 2>/dev/null || true
addgroup builder abuild
home=/home/builder
mkdir -p "$home"/.abuild
# abuild names the signature after the public key file, so the private
# key file has the name of the published key without ".pub".
priv=$home/.abuild/$keyname
if [ -n "${APK_BUILD_PRIVATE_KEY:-}" ]; then
	printf '%s\n' "$APK_BUILD_PRIVATE_KEY" > "$priv"
else
	echo "build.sh: no APK_BUILD_PRIVATE_KEY, so a throwaway key signs the packages"
	openssl genrsa -out "$priv" 2048 2>/dev/null
fi
chmod 600 "$priv"
openssl rsa -in "$priv" -pubout -out "$priv".pub 2>/dev/null
# The secret must be the private half of the published key.
if [ -n "${APK_BUILD_PRIVATE_KEY:-}" ] &&
	! cmp -s "$priv".pub "$WORK"/.ci/tools/apk/keys/"$keyname".pub; then
	echo "APK_BUILD_PRIVATE_KEY does not match the key $keyname.pub of D-Modem/.github" >&2
	exit 1
fi
cp "$priv".pub /etc/apk/keys/
{
	echo "PACKAGER_PRIVKEY=$priv"
	echo 'PACKAGER="D-Modem Authors <321592+Neo-Desktop@users.noreply.github.com>"'
} > "$home"/.abuild/abuild.conf

# The package files: the folder of the APKBUILD, the programs and the
# other files.
pkg=$home/pkg/$(basename "$pkgdir")
mkdir -p "$pkg"
cp -R "$pkgdir"/. "$pkg"/
for b in "$@"; do
	cp "$WORK/${b#*=}" "$pkg/${b%%=*}"
done
chown -R builder "$home"
su builder -c "cd $pkg && PKGVER=$PKGVER abuild checksum && PKGVER=$PKGVER abuild -d -P $home/packages"

mkdir -p "$WORK"/out/apk/"$arch" "$WORK"/out/keys
cp "$home"/packages/*/"$arch"/*.apk "$WORK"/out/apk/"$arch"/
cp "$priv".pub "$WORK"/out/keys/
ls -l "$WORK"/out/apk/"$arch"
