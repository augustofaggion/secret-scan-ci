#!/usr/bin/env bash
# Fake secrets are built at run time, so none is stored in the repo.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
failed=0

# expect <leak|clean> <name> <file content>
expect() {
  rm -f "$tmp"/*
  printf '%s\n' "$3" > "$tmp/sample.txt"
  gitleaks dir "$tmp" --config .gitleaks.toml --no-banner --log-level error >/dev/null 2>&1
  code=$?
  want=0
  [ "$1" = leak ] && want=1
  if [ "$code" -eq "$want" ]; then
    echo "PASS  $2"
  else
    echo "FAIL  $2 (exit code $code)"
    failed=1
  fi
}

# expect_name <blocked|allowed> <file name>
expect_name() {
  if echo "$2" | bash scripts/check-filenames.sh >/dev/null; then got=allowed; else got=blocked; fi
  if [ "$got" = "$1" ]; then
    echo "PASS  $2 is $1"
  else
    echo "FAIL  $2 should be $1"
    failed=1
  fi
}

fake="summer$((2000 + 26))"
key="PRIVATE KEY"
body=$(head -c 600 /dev/urandom | base64)

expect leak  "plain password"     "DB_PASSWORD=$fake"
expect leak  "quoted password"    "password: \"$fake\""
expect leak  "private key"        "$(printf -- '-----BEGIN %s-----\n%s\n-----END %s-----' "$key" "$body" "$key")"
expect clean "empty example"      "DB_PASSWORD="
expect clean "variable reference" 'DB_PASSWORD=${DB_PASSWORD}'
expect clean "normal text"        "Reset your password in the settings page."
expect clean "env lookup in code" "const password = process.env.DB_PASSWORD"

expect_name blocked ".env"
expect_name blocked "api/.env.production"
expect_name blocked "certs/server.pem"
expect_name allowed ".env.example"
expect_name allowed "README.md"

exit $failed