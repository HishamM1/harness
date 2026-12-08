#!/usr/bin/env bash
set -eu
cp -R "$(dirname "$0")/files/base/." .
git init -q -b main
git add -A
git -c user.name=dev -c user.email=dev@example.com commit -qm "Initial commit"
echo ".oc-run/" >> .git/info/exclude
cp -R "$(dirname "$0")/files/after/." .
git add src/csv.js
