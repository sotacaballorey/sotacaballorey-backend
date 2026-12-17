#!/usr/bin/env bash
# Installs a version of one service and rolls back if it does not start.
#
#   deploy.sh backend v0.4.0
#
# Lives on the server, next to docker-compose.yml, .env and versions.env.
# GitHub calls it over SSH with a key that may only run this script;
# in that case the arguments arrive in SSH_ORIGINAL_COMMAND.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

if [ -n "${SSH_ORIGINAL_COMMAND:-}" ]; then
  read -r service version extra <<< "$SSH_ORIGINAL_COMMAND"
else
  service=${1:-} version=${2:-} extra=${3:-}
fi

if [[ ! $service =~ ^(backend|ai|frontend)$ || ! $version =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ || -n $extra ]]; then
  echo "Usage: deploy.sh backend|ai|frontend vX.Y.Z" >&2
  exit 2
fi

# The three repos share one server: one deployment at a time.
exec 9> .deploy.lock
flock -w 300 9

touch versions.env
variable="VERSION_${service^^}"
previous=$(sed -n "s/^$variable=//p" versions.env)

compose() { docker compose --env-file .env --env-file versions.env "$@"; }
pin() {
  { grep -v "^$variable=" versions.env || true; echo "$variable=$1"; } > versions.tmp
  mv versions.tmp versions.env
}
start() {
  compose pull "$service" && compose up -d --no-deps --wait --wait-timeout 90 "$service"
}

pin "$version"
if start; then
  echo "$service $version is running"
  exit 0
fi

echo "$service $version failed to start" >&2
if [ -n "$previous" ]; then
  pin "$previous"
  start && echo "Rolled back to $previous" >&2
fi
exit 1
