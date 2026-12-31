#!/bin/sh

# Copyright (c) 2021 TAOS Data, Inc. <jhtao@taosdata.com>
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
# Package the built plugin in dist/ into a zip archive.
#
#   scripts/package.sh              # all platforms: <id>-<version>.zip
#   scripts/package.sh <os> <arch>  # single platform: <id>-<version>-<os>-<arch>.zip
#
# A single platform package only carries the backend binary of that platform
# (plus the shared frontend assets), which keeps the download small.
#
# Set SIGN_PLUGIN=1 to sign the staged plugin directory (requires GRAFANA_API_KEY
# or GRAFANA_ACCESS_POLICY_TOKEN). Signing has to happen after trimming, because
# MANIFEST.txt contains the checksum of every file in the package.

set -e

name=`jq '.id' -r src/plugin.json`
version=`jq '.info.version' -r src/plugin.json`

# Platforms with a prebuilt backend binary, matching `mage buildAll`.
supported_platforms="darwin/amd64 darwin/arm64 linux/amd64 linux/arm linux/arm64 windows/amd64"

os=$1
arch=$2
binary=""

if [ -n "$os" ] || [ -n "$arch" ]; then
  if [ -z "$os" ] || [ -z "$arch" ]; then
    echo "usage: $0 [<os> <arch>]" >&2
    echo "supported platforms: $supported_platforms" >&2
    exit 1
  fi
  if ! echo "$supported_platforms" | tr ' ' '\n' | grep -qx "${os}/${arch}"; then
    echo "unsupported platform: ${os}/${arch}" >&2
    echo "supported platforms: $supported_platforms" >&2
    exit 1
  fi
  # backend binaries are named <executable>_<os>_<arch>[.exe] by grafana-plugin-sdk-go
  binary="${name}_${os}_${arch}"
  if [ "$os" = "windows" ]; then
    binary="${binary}.exe"
  fi
  if [ ! -f "dist/$binary" ]; then
    echo "missing dist/$binary, build the backend first (yarn build:dist or mage buildAll)" >&2
    exit 1
  fi
  zipname="${name}-${version}-${os}-${arch}.zip"
  echo "generate plugin as $name for ${os}/${arch}"
else
  zipname="${name}-${version}.zip"
  echo "generate plugin as $name (all platforms)"
fi

rm -rf "$name"
cp -r dist "$name"

if [ -n "$binary" ]; then
  # keep only the backend binary of the requested platform
  for f in "$name"/"${name}"_*; do
    if [ "$(basename "$f")" = "$binary" ]; then
      continue
    fi
    rm -f "$f"
  done
  if [ ! -f "$name/$binary" ]; then
    echo "failed to stage $binary" >&2
    exit 1
  fi
fi

if [ "$SIGN_PLUGIN" = "1" ]; then
  echo "sign plugin $name"
  yarn sign --distDir "$name"
fi

rm -f "$zipname"
zip -r -q "$zipname" "$name"
echo "packaged to $zipname"
