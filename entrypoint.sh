#!/bin/bash
# Registers once with RUNNER_TOKEN, then runs the listener.
# The registration lives in the state volume; the runner dir comes fresh from the image on every start.
set -euo pipefail
cd ~/actions-runner
files=(.runner .credentials .credentials_rsaparams)

if [ -s ~/state/.runner ]; then
  for f in "${files[@]}"; do cp ~/state/"$f" .; done
else
  if [ -z "${RUNNER_TOKEN:-}" ]; then
    echo "Runner not registered: set RUNNER_TOKEN (a registration token) for the first start" >&2
    exit 1
  fi
  # --disableupdate: the image pins the version; bump it in the Containerfile.
  ./config.sh --unattended --replace --disableupdate \
    --url "$RUNNER_URL" --name "$RUNNER_NAME" --token "$RUNNER_TOKEN"
  for f in "${files[@]}"; do cp "$f" ~/state/; done
fi

# Jobs inherit this environment; the token is spent anyway, but keep it out.
unset RUNNER_TOKEN
exec ./run.sh
