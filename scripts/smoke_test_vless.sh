#!/bin/sh
set -eu

base_url="${1:-http://127.0.0.1:25500}"
synthetic_node='vless://00000000-0000-4000-8000-000000000000@example.com:443?encryption=none&security=reality&type=tcp&flow=xtls-rprx-vision&sni=www.example.com&fp=chrome&pbk=AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA&sid=0123456789abcdef#vless-reality-smoke-test'

output="$(
    curl -fsSG --max-time 20 "${base_url}/sub" \
        --data-urlencode 'target=clash' \
        --data-urlencode "url=${synthetic_node}" \
        --data-urlencode 'insert=false'
)"

assert_contains() {
    pattern="$1"
    description="$2"
    if ! printf '%s' "$output" | grep -Eq "$pattern"; then
        printf 'FAIL: missing %s\n' "$description" >&2
        exit 1
    fi
}

assert_contains 'type:[[:space:]]*vless' 'VLESS proxy type'
assert_contains 'flow:[[:space:]]*xtls-rprx-vision' 'Vision flow'
assert_contains 'reality-opts:' 'REALITY options'
assert_contains 'public-key:' 'REALITY public key'
assert_contains 'short-id:' 'REALITY short ID'
assert_contains 'client-fingerprint:[[:space:]]*chrome' 'client fingerprint'

printf 'PASS: VLESS REALITY Vision conversion is present\n'
