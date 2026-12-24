#!/bin/bash
# deploy.sh: make one tagged release of Queue Report current, only after it passed the probe.
# Exercise A of QBC14 DevOps week 3.
#
#   sudo bash ./deploy.sh v1.1.0
#
# Exit 0 when current points to the requested, probed release. Any other outcome: a nonzero exit,
# the reason on stderr, and current exactly as it was. The paths below are fixed by the lab.

A_ROOT=/opt/qbc14/week03/a
REPO=$A_ROOT/repo
RELEASES=$A_ROOT/releases
CURRENT=$A_ROOT/current
CONFIG=$A_ROOT/app.env
LABCTL=/opt/qbc14/week03/tools/labctl

die() { echo "deploy.sh: $1" >&2; exit "${2:-1}"; }

if (($# != 1 )); then
	echo "usage: sudo bash ./deploy.sh vMAJOR.MINOR.PATCH">&2
	exit 2
fi 
tag=$1
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "'$tag' is not a release tag such as v1.1.0" 2



[[ -f $A_ROOT/app.env ]] || die "missing $A_ROOT/app.env"
[[ -d $REPO  ]] || die "missing repository $REPO"
[[ -x $LABCTL ]] || die "$LABCTL is not executable"
for cmd in git tar mktemp diff chmod ln mv readlink; do
	command -v "$cmd" >/dev/null || die "command not found: $cmd"
done


commit=$(git -C "$REPO" rev-parse --verify --quiet "refs/tags/$tag^{commit}") \
	|| die "the repository has no tag $tag"


stage=""
new_link=""
cleanup(){
 if [[ -n $stage ]]; then rm -rf -- "$stage"; fi
 if [[ -n $new_link ]]; then rm -f -- "$new_link"; fi
}
trap cleanup EXIT
stage=$(mktemp -d "$A_ROOT/.staging.XXXXXX")
chmod 0755 "$stage"
git -C "$REPO" archive --format=tar "$commit" | tar -x -C "$stage"


release="$A_ROOT/releases/$tag"
if [[ -e $release || -L $release ]]; then
  [[ -d $release && ! -L $release ]] || die "$release is not a real directory"
  diff -r --no-dereference "$stage" "$release" >&2 \
    || die "$release differs from tag $tag; left untouched"
  "$LABCTL" probe-release a "$release" "$tag" || die "tests failed for $tag"
else
  "$LABCTL" probe-release a "$stage" "$tag" || die "tests failed for $tag"
  # publish: a rename, so a half-copied release is never visible
  mv -T "$stage" "$release"
  stage=""
fi

if [[ -L $CURRENT && $(readlink "$CURRENT") == "releases/$tag" ]]; then
  echo "deploy.sh: current already points to $tag"
else
  ln -s "releases/$tag" "$A_ROOT/.current.$$"
  new_link="$A_ROOT/.current.$$"
  mv -T "$new_link" "$CURRENT"
  new_link=""
  echo "deploy.sh: current -> releases/$tag"
fi
