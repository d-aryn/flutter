#!/usr/bin/env bash
# The layer rule: dependencies point down — screens → models → repositories → the world.
# Prints the offending files; prints nothing when the rule holds.
cd "$(dirname "$0")/.." || exit 1

# package:http only in core/api and in *_repository.dart
grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart

# no Material in a model, a repository or the API layer
grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api

exit 0
