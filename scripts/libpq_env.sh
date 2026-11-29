#!/usr/bin/env bash
# Nox loads libpq via dlopen("libpq.dylib"). Homebrew libpq is keg-only.
if [[ -d /opt/homebrew/opt/libpq/lib ]]; then
  export DYLD_LIBRARY_PATH="/opt/homebrew/opt/libpq/lib${DYLD_LIBRARY_PATH:+:$DYLD_LIBRARY_PATH}"
  export DYLD_FALLBACK_LIBRARY_PATH="/opt/homebrew/opt/libpq/lib${DYLD_FALLBACK_LIBRARY_PATH:+:$DYLD_FALLBACK_LIBRARY_PATH}"
elif [[ -d /usr/local/opt/libpq/lib ]]; then
  export DYLD_LIBRARY_PATH="/usr/local/opt/libpq/lib${DYLD_LIBRARY_PATH:+:$DYLD_LIBRARY_PATH}"
  export DYLD_FALLBACK_LIBRARY_PATH="/usr/local/opt/libpq/lib${DYLD_FALLBACK_LIBRARY_PATH:+:$DYLD_FALLBACK_LIBRARY_PATH}"
fi
