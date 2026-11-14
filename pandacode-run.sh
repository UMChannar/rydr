#!/bin/sh
set -eu
cd "$(dirname "$0")"
exec /Users/umchannar/Development/flutter/bin/flutter run --dart-define=DEMO_MODE=true "$@"
