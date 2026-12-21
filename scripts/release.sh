#!/bin/bash

# Copyright (c) 2022 TAOS Data, Inc. <jhtao@taosdata.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# This program is free software: you can use, redistribute, and/or modify
# it under the terms of the GNU Affero General Public License, version 3
# or later ("AGPL"), as published by the Free Software Foundation.
#
# This program is distributed in the hope that it will be useful, but WITHOUT
# ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
# FITNESS FOR A PARTICULAR PURPOSE.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program. If not, see <http://www.gnu.org/licenses/>.
#
# Bump the plugin version in package.json and src/plugin.json.
#
#   scripts/release.sh 4.0.3
#
# The bump has to be merged through a pull request (master is protected), and
# the release itself is started by pushing the matching tag afterwards:
#
#   git tag v4.0.3 && git push origin v4.0.3

newv=$1
if [ "$newv" = "" ]; then
  echo "$0 <version>"
  exit 1
fi

# sed -i differs between GNU and BSD (macOS), so replace the files through a
# temporary copy in the same directory.
for f in package.json src/plugin.json; do
  sed -E 's#"version":\s*.*$#"version": "'"$newv"'",#' "$f" > "$f.tmp"
  mv "$f.tmp" "$f"
done
sed -E 's#"updated":\s*.*$#"updated": "'"$(date +%F)"'"#' src/plugin.json > src/plugin.json.tmp
mv src/plugin.json.tmp src/plugin.json

# command -v git-cliff > /dev/null || \
#   (wget -c https://github.com/orhun/git-cliff/releases/download/v0.7.0/git-cliff-0.7.0-x86_64-unknown-linux-musl.tar.gz && \
#     tar xvf git-cliff-0.7.0-x86_64-unknown-linux-musl.tar.gz && \
#     install git-cliff-0.7.0/git-cliff /usr/bin/git-cliff)

# git cliff -t v$newv |tee CHANGELOG.md > /dev/null

echo "bumped version to $newv in package.json and src/plugin.json"
echo
echo "next steps:"
echo "  1. add the release notes to CHANGELOG.md"
echo "  2. git commit -am \"chore(release): prepare v$newv\" and merge it through a pull request"
echo "  3. tag the merged commit to start the release:"
echo "       git checkout master && git pull"
echo "       git tag v$newv && git push origin v$newv"
