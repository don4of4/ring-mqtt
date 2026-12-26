# Notes for agents working in this fork

This is `don4of4/ring-mqtt`, a fork of `tsightler/ring-mqtt`. `main` here is the
source of the image its owner runs. It is upstream `dev` plus a few patches, so it is
usually ahead of upstream's latest release.

**Upstream base: 593a65025f6e30a1a5762e6f904c6305a1a422fb**

## Working rules

- Branches and pull requests stay in this fork. Pass `-R don4of4/ring-mqtt` to every
  `gh` command, because `gh` can pick the upstream repository by default. Post nothing
  upstream unless the owner asks for it.
- A merge deploys nothing. The owner decides when the running container is updated.
- Never start a second instance with a real Ring login. Refresh tokens rotate, so a
  second instance can log out the first one.

## What differs from upstream

- `ringstream/main.go`, `signaling.go`, `ice_test.go`: container and VM bridges are left
  out of ICE gathering. With host networking and many Docker networks, Ring otherwise
  closes sessions with code 9, "Too many messages in the queue". Every image needs this
  patch until upstream has its own fix.
- `Dockerfile`, `ringstream/go.mod`, `package.json`, `package-lock.json`: Go 1.27 (1.25
  no longer gets security fixes), security updates for `pion/dtls`, `golang.org/x/net` and
  `ws`, and an override that moves `tar` to 8.x.
- `.github/workflows/release.yml`: runs only in the upstream repository. Without that
  condition, a push to this fork's `main` would publish an image and a release.
- `.github/workflows/ci.yml`, `.github/smoke-test.sh`, `eslint.config.js` and this file.

## Checks

CI runs all of these on pull requests and on `main`:

    npm ci --ignore-scripts && npx eslint . && npm audit --omit=dev
    cd ringstream && go vet ./... && go test ./... && go run golang.org/x/vuln/cmd/govulncheck@v1.11.0 ./...
    docker build -t ring-mqtt:test . && .github/smoke-test.sh ring-mqtt:test

`npm test` is an upstream stub that always fails.

`npm ci` and Docker builds need normal file modes. On ZFS directories with inherited
ACLs, export the commit somewhere else first:

    git -c tar.umask=0022 archive HEAD | tar -xpf - -C <empty directory>

Do not pipe the archive straight into `docker build`, which would skip `.dockerignore`.

## Taking in new upstream commits

Pull requests are squash merged, so Git does not know which upstream commits `main`
already has. Apply the difference between the old and new base instead of merging:

    git fetch upstream
    git switch -c sync-upstream origin/main
    git diff --binary <old base> upstream/dev | git apply --3way --index

Then update the base SHA above, drop any patch upstream has taken, and open a pull
request. The fork's `dev` branch is a plain mirror of upstream `dev`; do not commit to it.

## Image tags

Tag images `6.0.0-dev-<upstream base>-<commit>`, for example
`6.0.0-dev-593a650-1a2b3c4`. The scheduled upstream check reads the base from the tag.
