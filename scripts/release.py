#!/usr/bin/env python3

# Copyright (c) 2024 TAOS Data, Inc. <jhtao@taosdata.com>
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

import os
import sys
import json
import re
import subprocess
from datetime import datetime

def update_json(file, key, new_value):
    with open(file, 'r+') as f:
        content = f.read()
        pattern = f'"{key}": ".*?"'
        replacement = f'"{key}": "{new_value}"'
        content = re.sub(pattern, replacement, content)
        f.seek(0)
        f.write(content)
        f.truncate()

newv = sys.argv[1]
print(newv)

ci = os.path.realpath(os.path.dirname(sys.argv[0]))

update_json('package.json', 'version', newv)
update_json('src/plugin.json', 'version', newv)
update_json('src/plugin.json', 'updated', datetime.now().strftime('%Y-%m-%d'))

# Uncomment the following lines if you want to use git-cliff
# subprocess.run(['wget', '-c', 'https://github.com/orhun/git-cliff/releases/download/v0.7.0/git-cliff-0.7.0-x86_64-unknown-linux-musl.tar.gz'])
# subprocess.run(['tar', 'xvf', 'git-cliff-0.7.0-x86_64-unknown-linux-musl.tar.gz'])
# subprocess.run(['install', 'git-cliff-0.7.0/git-cliff', '/usr/bin/git-cliff'])

# subprocess.run(['git', 'cliff', '-t', f'v{newv}'], stdout=subprocess.DEVNULL)

# The bump has to be merged through a pull request (master is protected), and the
# release itself is started by pushing the matching tag afterwards:
#
#   git tag v4.0.3 && git push origin v4.0.3
print(f'bumped version to {newv} in package.json and src/plugin.json')
print('next steps:')
print('  1. add the release notes to CHANGELOG.md')
print(f'  2. git commit -am "chore(release): prepare v{newv}" and merge it through a pull request')
print('  3. tag the merged commit to start the release:')
print('       git checkout master && git pull')
print(f'       git tag v{newv} && git push origin v{newv}')
