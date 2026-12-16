#!/usr/bin/env bash
set -euo pipefail
state=/run/qbc14-week02
[[ $# == 2 && $EUID == 0 ]]
[[ $(cat "$state/exercise") == c ]]
[[ -f "$1" && ! -e "$2" ]]
openssl x509 -req -days 2 -sha256 -in "$1" -CA "$state/ca.crt" \
  -CAkey "$state/ca/ca.key" -CAcreateserial -CAserial "$state/ca/serial" \
  -out "$2" -extfile <(printf 'basicConstraints=critical,CA:FALSE\nextendedKeyUsage=serverAuth\nsubjectAltName=DNS:queue.week2.test\n')
