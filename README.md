# github-runner

A GitHub Actions self-hosted runner image for linux/arm64. It includes rootless podman so jobs can build images inside the container.

Every push to `main` builds and pushes the image to `ghcr.io/willjunx/github-runner`, with two tags:
- `<runner version>`, which moves to the latest build;
- `<runner version>-<commit>`, which never changes.

## Running it

The container needs:
- `RUNNER_URL` and `RUNNER_NAME`;
- `RUNNER_TOKEN` for the first start only (a registration token);
- a volume at `/home/podman/state`. The registration is saved there, so later starts need no token.

The runner can't update itself. Bump `RUNNER_VERSION` and `RUNNER_SHA256` in the `Containerfile` within about 30 days of each runner release, because GitHub refuses older runners.
