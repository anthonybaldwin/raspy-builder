# raspy-builder

Builds upstream projects that ship a Dockerfile but publish no image, and pushes
them to GHCR (arm64) so they can be digest-watched and updated like any normal
image. Targets are git submodules under `vendor/`, listed in `targets.json`.

A target builds **only when its submodule moves** — never on plain code/doc
commits. Twice daily a `watch` job checks each upstream and rebuilds the ones that
changed; a manual pin bump (push) builds the changed targets; or run it by hand
from the Actions tab, picking a target — and `force` to rebuild a current pin
without waiting for an upstream change.

## Targets

- `ebay-mcp` — [YosefHayim/ebay-mcp](https://github.com/YosefHayim/ebay-mcp). Upstream 3.x is a
  stdio-only server with no Dockerfile, so `dockerfiles/ebay-mcp.Dockerfile` packages its unmodified
  source (Node 24, upstream lockfile). Follows release tags (`vX.Y.Z`), not every commit; the image is
  tagged with the release as well as `latest`.
- `mlbserver` — [tonywagner/mlbserver](https://github.com/tonywagner/mlbserver) (upstream does publish
  `tonywagner/mlbserver` on Docker Hub, but only sporadically — it trails master by months — so we build HEAD)

## Add a target

```bash
git submodule add <url> vendor/<name>
# add { "name", "context", "dockerfile" } to targets.json
# or, with our own Dockerfile: { "name", "context", "file": "dockerfiles/<name>.Dockerfile" }
# add "track": "tags" to follow upstream's newest vX.Y.Z tag instead of its branch
git commit -am "add <name>" && git push   # builds the new target
```

## Bump a pin manually

```bash
git submodule update --remote --recursive
git commit -am "bump" && git push
```
