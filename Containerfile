# GitHub's self-hosted runner plus rootless podman for nested image builds (linux/arm64).
# Built and pushed to ghcr.io/willjunx/github-runner by .github/workflows/build.yaml.
FROM quay.io/podman/stable:v5.4
LABEL org.opencontainers.image.source=https://github.com/willjunx/github-runner

# The runner can't self-update (--disableupdate) and GitHub refuses runners ~30 days behind a
# release: bump both from https://github.com/actions/runner/releases (actions-runner-linux-arm64).
ARG RUNNER_VERSION=2.338.2
ARG RUNNER_SHA256=670adb2f268fe21dcbb58b3db0e0aa9d5b3bddfe2c651481336e561ff86de945

# git/make/gh are what retro's release job runs; procps-ng gives the health check pgrep.
RUN dnf -y install git make gh procps-ng && dnf clean all

WORKDIR /home/podman/actions-runner
RUN curl -fsSLo runner.tgz https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-arm64-${RUNNER_VERSION}.tar.gz \
 && echo "${RUNNER_SHA256}  runner.tgz" | sha256sum -c - \
 && tar xzf runner.tgz && rm runner.tgz \
 && ./bin/installdependencies.sh && dnf clean all \
 && mkdir -p /home/podman/state \
 && chown -R podman:podman /home/podman/actions-runner /home/podman/state

COPY entrypoint.sh /usr/local/bin/runner-entrypoint
# run.sh is PID 1 and ignores SIGTERM unless this makes it trap and forward it; without it a stop
# SIGKILLs the listener, its broker session stays open and the next start hits Conflict for minutes.
ENV RUNNER_MANUALLY_TRAP_SIG=1
USER podman
ENTRYPOINT ["/usr/local/bin/runner-entrypoint"]
