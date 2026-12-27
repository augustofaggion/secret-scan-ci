#!/usr/bin/env bash
# Reads file names from stdin and fails if one is forbidden.
forbidden='(^|/)(\.env(\..+)?|id_rsa|id_ed25519|.+\.(pem|key|p12|pfx))$'
allowed='(^|/)\.env\.example$'

bad=$(grep -E "$forbidden" | grep -Ev "$allowed")
if [ -n "$bad" ]; then
  echo "Blocked files:"
  echo "$bad"
  exit 1
fi