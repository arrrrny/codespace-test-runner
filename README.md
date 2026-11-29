# codespace-test-runner

A minimal demo proving **GitHub Codespaces as a long-running-test offload
target** — spin up a remote 4-core machine, run a deliberately slow suite there,
and keep your local host (and the forklift pool lanes) free.

## What's here

- `.devcontainer/devcontainer.json` — points `image:` at
  `ghcr.io/arrrrny/devcontainer-dart-flutter:latest`, a warm image with **Dart +
  Flutter already on PATH** (built + version-bumped by
  `arrrrny/devcontainer-dart-flutter` CI). 4 CPU / 8 GB / 32 GB, sshd for
  remote command execution.
- `test/long_running_test.dart` — a suite whose wall time is real elapsed time
  (`TEST_COUNT` tests × `TEST_SECONDS` each), standing in for an
  integration/e2e/fuzz matrix.

No post-create download: the toolchains are baked into the image, so a new
codespace starts warm.

## Use it

```bash
# create a codespace (prints its name)
gh codespace create -R arrrrny/codespace-test-runner

# run the long suite ON the remote machine
gh codespace exec -c <codespace-name> -- \
  'TEST_COUNT=20 TEST_SECONDS=10 dart run test/long_running_test.dart'

# stop it when done (billing stops; the machine can auto-delete)
gh codespace stop -c <codespace-name>
```

## Why

Long test runs (emulators, fuzz sweeps, full `dart test` matrices) shouldn't
occupy a shared dev host. A Codespace is an isolated, right-sized, disposable
machine that absorbs the load and disappears — the same offload pattern the
forklift pool wants for its heaviest lanes.