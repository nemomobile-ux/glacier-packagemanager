#!/bin/bash
# Adds, disables, enables and removes a repository with the RPM helper, as the Repositories page does.
# Usage: rpm-repositories.sh HELPER WORKDIR
# libzypp reads ZYPP_CONF, so the repository files go to WORKDIR and no root is needed.
set -e
HELPER=$1
WORKDIR=$2

rm -rf "$WORKDIR"
mkdir -p "$WORKDIR/repos.d"
cat > "$WORKDIR/zypp.conf" << CONF
[main]
reposdir = $WORKDIR/repos.d
cachedir = $WORKDIR/cache
configdir = $WORKDIR/config
CONF
export ZYPP_CONF=$WORKDIR/zypp.conf
export ZYPP_LOGFILE=$WORKDIR/zypp.log
REPO=$WORKDIR/repos.d/Test-repository.repo

"$HELPER" --add-repo "Test repository" "https://download.example.org/test/"
grep -q '^baseurl=https://download.example.org/test/$' "$REPO"
grep -q '^enabled=1$' "$REPO"

"$HELPER" --disable-repo Test-repository
grep -q '^enabled=0$' "$REPO"

"$HELPER" --enable-repo Test-repository
grep -q '^enabled=1$' "$REPO"

"$HELPER" --remove-repo Test-repository
test ! -e "$REPO"

# Without a name the alias comes from the URL
"$HELPER" --add-repo "" "https://download.example.org/test/"
test -e "$WORKDIR/repos.d/download.example.org-test.repo"

# A repository that does not exist is an error
! "$HELPER" --remove-repo No-such-repository
echo "PASS"
