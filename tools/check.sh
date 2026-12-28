#!/bin/bash
# Runs the analyzer and all tests, and saves the output to tools/check.log
# so the results can be read later. Usage: ./tools/check.sh
cd "$(dirname "$0")/.." || exit 1
{
  echo "== $(date) =="
  flutter --version
  flutter pub get
  echo "== analyze =="
  flutter analyze
  echo "== test =="
  flutter test
  echo "== done, exit $? =="
} 2>&1 | tee tools/check.log
