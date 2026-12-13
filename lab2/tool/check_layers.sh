#!/usr/bin/env bash
# Prints every rule break; prints NOTHING when the layers are clean (R10, R6, R19, R38, R41).
cd "$(dirname "$0")/.." || exit 1

# package:http only in core/api and *_repository.dart
grep -rl "package:http" lib/ | grep -v -E '^lib/core/api/|_repository\.dart$'
# Http… repositories named only in main.dart (the composition root) and their own files
grep -rlE "\bHttp[A-Z][A-Za-z]*Repository\b" lib/ | grep -v -E '^lib/main\.dart$|/http_[a-z_]+_repository\.dart$'
# fromEnvironment only in core/env.dart
grep -rl "fromEnvironment" lib/ | grep -v '^lib/core/env\.dart$'
# no print(), no swallowed errors, no utils.dart, no Temporary directory
grep -rnE "(^|[^a-zA-Z_.])print\(" lib/
grep -rnE "catch \(e\) \{\s*\}" lib/
find lib -name 'utils.dart'
grep -rn "getTemporaryDirectory" lib/
exit 0
