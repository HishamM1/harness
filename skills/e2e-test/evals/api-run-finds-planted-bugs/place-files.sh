#!/usr/bin/env bash
set -eu
cp -R "$(dirname "$0")/files/." .
git init -q -b main
git add -A
git -c user.name=e2e -c user.email=e2e@example.invalid commit -qm "Add notes app"
