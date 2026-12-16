#!/bin/bash
# make index of vmware-module git sources, based on branches available
#
REPOS=( $(awk '!/^(#|$)/{print $1}' git_sources) )
TMP_DIR=$(mktemp -d setup_XXXXXX)
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

INDEX=vmware-source-index.txt
now=$(date)
user=$(id -urn)
host=$(hostname)
echo "# vmware-modules github index created by ${user}@${host} at $now" >$INDEX

CANDIDATE_NAMES=(
  "w${VERSION}"
  "workstation-${VERSION}"
  "${VERSION}"
)
for repo in "${REPOS[@]}" ; do
    auth=$(echo $repo |awk -F/ '{print $1}')
    repo=$(echo $repo |awk -F/ '{print $2}')
    echo https://github.com/${auth}/${repo}.git ${TMP_DIR}/vmware-host-modules
    git clone https://github.com/${auth}/${repo}.git ${TMP_DIR}/vmware-host-modules
   
    pushd ${TMP_DIR}/vmware-host-modules
    git config set core.pager cat
    BRL=( $(git branch --list -a | awk '{print $1}' ) )
    popd
    rm -rf $TMP_DIR/vmware-host-modules
    for ver in "${BRL[@]}" ; do
        cver=$(echo $ver | sed 's/^remotes\/origin\/(workstation\-|w)?([1-9][0-9]?\.[0-9]+\.[0-9]+)$/\2/' -E)
        if [ "$cver" != "$ver" ]
        then
            dver=$(echo $ver | sed 's/^remotes\/origin\///' )
            echo "$cver https://github.com/$auth/$repo/archive/refs/heads/${dver}.zip" >>$INDEX
        fi
    done
done
echo "done."
