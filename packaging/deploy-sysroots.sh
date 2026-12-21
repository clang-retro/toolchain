#!/bin/sh
# Publish each sysroot archive in the release of its own repository.
#
#   packaging/deploy-sysroots.sh DIST TAG
#
#   DIST     the release files. The sysroot archives are
#            DIST/clang-retro-sysroot-NAME.tar.xz.
#   TAG      the release tag: nightly, or a release such as v0.2.0
#
#   SOURCES  the source commits, "REPO SHA REPO SHA ..." (the sources output
#            of the Toolchain workflow). The release tag in each repository
#            goes on the commit that the sysroots were built from.
#   GH_TOKEN a token that can write releases in the sysroot repositories.
#            When it is empty, every sysroot stays in DIST.
#   OWNER    the GitHub organization (default clang-retro)
#   HUB      the repository that runs this script and publishes DIST
#            (default toolchain)
#   MIRROR   "REPO FILE..." : also put these files of DIST in the release
#            of REPO (for the download links of a repository that published
#            them before)
#   DRY_RUN  1: show the gh commands, do not run them
#
# The list packaging/sysroots.txt gives the repository of each sysroot.
# For each repository other than HUB, the script uploads its sysroot
# archives and a SHA256SUMS file to the release TAG of that repository, and
# removes the archives from DIST. If an upload fails, the archives of that
# repository stay in DIST and the script gives a warning.
#
# At the end, the script writes DIST/SYSROOTS.txt: one line "NAME REPO" for
# each sysroot, which tells install.sh and get-toolchain.sh where it is.
set -eu
dist=${1:?usage: deploy-sysroots.sh DIST TAG} tag=${2:?}
owner=${OWNER:-clang-retro}
hub=${HUB:-toolchain}
MIRROR=${MIRROR:-}
here=$(cd "$(dirname "$0")" && pwd)
catalog=$here/sysroots.txt
SOURCES=${SOURCES:-}
GH_TOKEN=${GH_TOKEN:-}
export GH_TOKEN

# Run a gh command, or show it when DRY_RUN is 1.
run_gh() {
  if [ "${DRY_RUN:-}" = 1 ]; then echo "+ gh $*" >&2; else gh "$@"; fi
}

# Print the repository of sysroot $1 (HUB when the list does not have it).
repo_of() {
  awk -v n="$1" -v h="$hub" '$1 == n { print $2; found = 1 } END { if (!found) print h }' "$catalog"
}

# Print the commit of repository $1 in SOURCES, or nothing.
sha_of() {
  printf '%s\n' $SOURCES | awk -v r="$1" 'prev == r { print; exit } { prev = $0 }'
}

# Upload the files in directory $2 to release $tag of repository $1, with
# the release notes in $3. The nightly is changed in place, so that its
# download links do not change.
upload() {
  r=$owner/$1 files=$2 notes=$3
  sha=$(sha_of "$1")
  if [ "$tag" = nightly ] && run_gh release view nightly -R "$r" >/dev/null 2>&1; then
    run_gh release upload nightly "$files"/* -R "$r" --clobber
    # Remove the old sysroot archives that this build did not make. Other
    # old files stay, so that their links keep working.
    run_gh api "repos/$r/releases/tags/nightly" --jq '.assets[] | "\(.id) \(.name)"' |
    while read -r id name; do
      case $name in clang-retro-sysroot-*) ;; *) continue ;; esac
      [ -e "$files/$name" ] || { echo "Deleting $1 $name" >&2; run_gh api -X DELETE "repos/$r/releases/assets/$id"; }
    done
    # Moving the tag can fail when the token cannot change workflow files
    # and the new commit changes them. The files are correct, so only warn.
    if [ -n "$sha" ]; then
      run_gh api -X PATCH "repos/$r/git/refs/tags/nightly" -f sha="$sha" -F force=true >/dev/null ||
        echo "::warning::Could not move the nightly tag of $r to $sha"
    fi
    run_gh release edit nightly -R "$r" --prerelease --title "Nightly sysroots $(date -u +%Y-%m-%d)" --notes-file "$notes"
  elif [ "$tag" = nightly ]; then
    run_gh release create nightly "$files"/* -R "$r" --prerelease --latest=false \
      ${sha:+--target "$sha"} --title "Nightly sysroots $(date -u +%Y-%m-%d)" --notes-file "$notes"
  elif run_gh release view "$tag" -R "$r" >/dev/null 2>&1; then
    run_gh release upload "$tag" "$files"/* -R "$r" --clobber
  else
    run_gh release create "$tag" "$files"/* -R "$r" ${sha:+--target "$sha"} \
      --title "Sysroots $tag" --notes-file "$notes"
  fi
}

index=$dist/SYSROOTS.txt
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
: > "$work/index"

# Sort the archives by repository.
for f in "$dist"/clang-retro-sysroot-*.tar.xz; do
  [ -e "$f" ] || continue
  n=${f##*/clang-retro-sysroot-}; n=${n%.tar.xz}
  echo "$n $(repo_of "$n")" >> "$work/index"
done

# Write the index now, for the mirror, and again at the end, when some
# uploads may have failed.
sort "$work/index" > "$index"
mirror_repo=${MIRROR%% *}
for repo in $(awk '{ print $2 }' "$work/index" | sort -u); do
  names=$(awk -v r="$repo" '$2 == r { print $1 }' "$work/index")
  [ "$repo" = "$hub" ] && continue
  if [ -z "$GH_TOKEN" ] && [ "${DRY_RUN:-}" != 1 ]; then
    echo "::notice::No deploy token: the $repo sysroots stay in the $hub release"
    for n in $names; do sed -i "s/^$n $repo\$/$n $hub/" "$work/index"; done
    continue
  fi
  # One directory of files for each repository.
  d=$work/$repo
  mkdir "$d"
  for n in $names; do ln "$dist/clang-retro-sysroot-$n.tar.xz" "$d/"; done
  if [ -n "$MIRROR" ] && [ "$repo" = "$mirror_repo" ]; then
    for f in ${MIRROR#* }; do [ -e "$dist/$f" ] && cp "$dist/$f" "$d/"; done
  fi
  (cd "$d" && sha256sum -- * > SHA256SUMS)
  {
    echo "The $repo sysroots of clang-retro $tag, built by the Toolchain workflow of $owner/$hub."
    echo
    for n in $names; do echo "- \`clang-retro-sysroot-$n.tar.xz\`"; done
    echo
    echo "Install them with the compiler: \`curl -fsSL https://clang-retro.github.io/install.sh | sh -s -- NAME\`. The compiler and the full packages are in the $tag release of $owner/$hub."
    echo
    echo "Sources: \`$SOURCES\`"
  } > "$work/$repo.md"
  # Not in an "if": there, the shell would not stop at the first error.
  set +e
  (set -e; upload "$repo" "$d" "$work/$repo.md")
  rc=$?
  set -e
  if [ $rc = 0 ]; then
    echo "Published $names in $owner/$repo $tag" >&2
    [ "${DRY_RUN:-}" = 1 ] || for n in $names; do rm -f "$dist/clang-retro-sysroot-$n.tar.xz"; done
  else
    echo "::warning::Could not publish the $repo sysroots in $owner/$repo; they stay in the $hub release"
    for n in $names; do sed -i "s/^$n $repo\$/$n $hub/" "$work/index"; done
  fi
done

sort "$work/index" > "$index"
cat "$index"
