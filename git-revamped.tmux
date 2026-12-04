#!/bin/sh

git_revamped_dir=$(cd "$(dirname "$0")" && pwd)
"${git_revamped_dir}/bin/git-revamped" apply
