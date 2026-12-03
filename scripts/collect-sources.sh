#!/bin/sh
# Collects the source of every package in an Alpine image, as Alpine built it: each package's build recipe from
# aports (APKBUILD and patches) at the commit Alpine built it from, and the upstream sources the recipe names,
# checked against the recipe's sha512 sums.
#
# Usage: collect-sources.sh <installed> <output directory>
#   installed is the image's /lib/apk/db/installed, which records each package's aports commit. Runs as root in
#   the image's own Alpine release.
set -eu

installed=$1
out=$2
# Alpine keeps every source file it builds from; abuild tries this copy first. Upstream links go stale (ncurses'
# snapshots move), and this is the exact file Alpine used. The recipe's sha512 sums are checked either way.
export DISTFILES_MIRROR="${DISTFILES_MIRROR:-https://distfiles.alpinelinux.org/distfiles/v3.22}"

apk add --no-cache --quiet abuild git
mkdir -p "$out"
out=$(cd "$out" && pwd)

# One line per source package: "<origin> <version> <aports commit>".
packages=$(awk -F: '
    /^V:/ { version = $2 } /^o:/ { origin = $2 } /^c:/ { commit = $2 }
    /^$/  { if (origin != "") print origin, version, commit; origin = version = commit = "" }
    END   { if (origin != "") print origin, version, commit }
' "$installed" | sort -u)
[ -n "$packages" ] || { echo "no packages in $installed" >&2; exit 1; }

aports=$(mktemp -d)
git init --quiet "$aports"
git -C "$aports" remote add origin https://github.com/alpinelinux/aports.git

echo "$packages" | while read -r origin version commit; do
    git -C "$aports" fetch --quiet --depth 1 --filter=blob:none origin "$commit"
    dir=main/$origin
    git -C "$aports" cat-file -e "$commit:$dir/APKBUILD" 2>/dev/null || dir=community/$origin
    git -C "$aports" cat-file -e "$commit:$dir/APKBUILD" 2>/dev/null || {
        echo "$origin: no APKBUILD at aports $commit" >&2
        exit 1
    }
    dest="$out/$origin-$version"
    mkdir -p "$dest"
    git -C "$aports" archive "$commit" "$dir" | tar -x -C "$dest" --strip-components 2
    pkgver=$(sed -n 's/^pkgver=//p' "$dest/APKBUILD")
    pkgrel=$(sed -n 's/^pkgrel=//p' "$dest/APKBUILD")
    [ "$pkgver-r$pkgrel" = "$version" ] || {
        echo "$origin: the image has $version, its recipe at $commit says $pkgver-r$pkgrel" >&2
        exit 1
    }
    (cd "$dest" && SRCDEST="$dest" abuild -F fetch >"$dest.log" 2>&1 && SRCDEST="$dest" abuild -F verify >>"$dest.log" 2>&1) || {
        echo "$origin: couldn't fetch or check its source:" >&2
        tail -5 "$dest.log" >&2
        exit 1
    }
    rm -f "$dest.log"
    echo "$commit" > "$dest/APORTS_COMMIT"
    echo "$origin $version (aports $commit)"
done

cat > "$out/README.md" <<'NOTE'
# Source of the packages in this image

Each directory is one Alpine package as Alpine built it for the image: its APKBUILD (the build script) and
patches from aports (https://gitlab.alpinelinux.org/alpine/aports) at the commit in APORTS_COMMIT, the commit
Alpine built that package from, and the upstream source the APKBUILD names, checked against its sha512 sums.
Each package's licence is in packages.txt, beside this archive in the release.
NOTE
