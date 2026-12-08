#!/usr/bin/env bash
set -eu
cp -R "$(dirname "$0")/files/." .
git init -q -b main
echo ".agy-run/" >> .git/info/exclude
git add -A
git -c user.name=dev -c user.email=dev@example.com commit -qm "Initial commit"
