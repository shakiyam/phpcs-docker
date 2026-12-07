#!/bin/bash
set -Eeu -o pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
readonly SCRIPT_DIR
# shellcheck disable=SC1091
. "$SCRIPT_DIR"/colored_echo.sh
# shellcheck disable=SC1091
. "$SCRIPT_DIR"/container_engine.sh

readonly COMPOSER_IMAGE="docker.io/composer:2.11"

if [[ $# -ne 1 || $1 != --allow-only=* ]]; then
  echo_error 'Usage: composer_licenses.sh --allow-only="LICENSE;LICENSE..."'
  exit 1
fi
ALLOW_ONLY="${1#--allow-only=}"
readonly ALLOW_ONLY

CONTAINER_ENGINE=$(detect_container_engine)
readonly CONTAINER_ENGINE
if [[ $CONTAINER_ENGINE == docker ]]; then
  ENGINE_OPTS=(-u "$(id -u):$(id -g)")
else
  ENGINE_OPTS=(--security-opt label=disable)
fi
readonly ENGINE_OPTS

# Composer lists alternative licenses in one array (disjunctive), so a package passes when any of them is allowed.
# shellcheck disable=SC2016
readonly CHECK_CODE='
$allowed = explode(";", $argv[1]);
$report = json_decode(stream_get_contents(STDIN), true, 512, JSON_THROW_ON_ERROR);
$status = 0;
foreach ($report["dependencies"] as $name => $package) {
    $licenses = $package["license"];
    printf("%s %s %s\n", $name, $package["version"], $licenses === [] ? "(none)" : implode(" OR ", $licenses));
    if (array_intersect($licenses, $allowed) === []) {
        fwrite(STDERR, "License not allowed: $name\n");
        $status = 1;
    }
}
exit($status);
'

# --locked reads composer.lock, so no vendor directory is needed.
# shellcheck disable=SC2016
$CONTAINER_ENGINE container run \
  --name "composer_licenses_$(uuidgen | head -c8)" \
  --rm \
  "${ENGINE_OPTS[@]}" \
  -v "$PWD"/composer.json:/app/composer.json:ro \
  -v "$PWD"/composer.lock:/app/composer.lock:ro \
  -w /app \
  "$COMPOSER_IMAGE" sh -c 'set -o pipefail; composer licenses --no-dev --locked --format=json | php -r "$1" -- "$2"' sh "$CHECK_CODE" "$ALLOW_ONLY"
