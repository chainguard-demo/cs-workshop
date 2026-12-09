# Renovate with Chainguard Containers

A hands-on lab: Renovate pins a uv app's Chainguard images to digests, keeps those
digests current, and refreshes `uv.lock`, all as pull requests you review. It runs
entirely on your laptop. A throwaway [Forgejo](https://forgejo.org/) container stands
in for GitHub, so Renovate opens real PRs without touching your real repos.

**Time:** about 20 minutes. **You need:** Docker. The scripts pull two upstream images:
`ghcr.io/renovatebot/renovate` (`latest` is ~1.8 GB, `full` is ~10 GB) and
`codeberg.org/forgejo/forgejo:11`. Pull them before a live session. Both run without
a login, so anyone can follow along. If your organization has Chainguard's Renovate
image, use it instead: `RENOVATE_IMAGE=cgr.dev/<your-org>/renovate:latest ./scripts/run-renovate.sh`
(log in to `cgr.dev` first). That image handles the digest PR. It doesn't include `uv`,
so for the `uv.lock` PR, add the `uv` and `python-3.11` packages to it with
[Custom Assembly](https://www.chainguard.dev/docs/chainguard/containers/custom-assembly/custom-assembly-console).

```
app/                   the sample repo: Dockerfile, pyproject.toml, uv.lock, renovate.json
scripts/               forgejo-up.sh, run-renovate.sh, merge-and-build.sh, forgejo-down.sh
github/                a starting point for running Renovate in GitHub Actions
gitlab/                a starting point for running Renovate in GitLab CI
```

## 1. Look at the starting point

```sh
cd keeping-up-with-latest/renovate
cat app/Dockerfile
```

The app is built in two stages, both from `cgr.dev/chainguard/python`:

- The **build stage** (`latest-dev`) has no digest, so whatever `latest-dev` points at
  today is what you get.
- The **runtime stage** (`latest`) is pinned to a digest from a few days back. It's
  reproducible, but it's missing every rebuild since then.

`uv.lock` is deliberately stale too (`requests 2.31.0`, `certifi 2024.2.2`). Build it
and run it:

```sh
docker build -q -t renovate-lab:before app
docker run --rm --network none renovate-lab:before
# requests 2.31.0, certifi 2024.02.02
```

> **Note:** The runtime digest in `app/Dockerfile` must still be pullable. If the
> build can't find it, replace it with any older digest of
> `cgr.dev/chainguard/python:latest` (`docker images --digests`, or
> `chainctl image history`). Renovate only needs it to differ from the current one.

## 2. The config

`app/renovate.json` is what you'd commit to a repo:

| Rule | Why |
|------|-----|
| `extends: config:recommended` | Renovate's sensible defaults |
| `pinDigests: true` on `docker` | Add a digest to every image. The tag stays, for humans. |
| `groupName: Chainguard images` on `cgr.dev/**` | One PR for all Chainguard bumps, not one per image |
| `enabled: false` on `major` | Stay inside a version stream. Jumping streams is a deliberate change. |
| `lockFileMaintenance` | A PR that relocks `uv.lock` (runs `uv lock --upgrade`) |
| `requires-python` disabled | The Python version comes from the image tag |

The lab sets the lock-file schedule to `at any time` so it runs now. In a real repo,
give it a window, e.g. `"schedule": ["before 6am on monday"]`.

## 3. Dry run: what would Renovate do?

No forge needed. Renovate's [local platform](https://docs.renovatebot.com/modules/platform/local/)
reads the folder and reports what it would change:

```sh
cd app
docker run --rm -v "$PWD":/usr/src/app -w /usr/src/app -e LOG_LEVEL=debug \
  ghcr.io/renovatebot/renovate:latest renovate --platform=local 2>&1 \
  | grep -E 'depCount|"depName": "cgr|"updateType"|"newDigest"|"branchName"'
cd ..
```

You should see:

- `"dockerfile": {"fileCount": 1, "depCount": 2}`: it found both images.
- `"updateType": "pinDigest"` for the build stage: add a digest.
- `"updateType": "digest"` for the runtime stage: the pinned digest is behind.
- `"branchName": "renovate/chainguard-images"` for both: one grouped PR.

A `Rate limit exceeded for api.github.com` warning is expected. Renovate fetches
changelog links from GitHub, and anonymous requests are rate-limited. In GitHub
Actions the job's token covers it.

## 4. Real PRs on a local forge

```sh
./scripts/forgejo-up.sh      # starts Forgejo on http://localhost:3300 and pushes app/ as lab/renovate-lab
./scripts/run-renovate.sh    # one Renovate run against it
```

`forgejo-up.sh` uses port 3300. If that's taken, run `PORT=3400 ./scripts/forgejo-up.sh`
and pass the same `PORT` to `merge-and-build.sh`.

Open <http://localhost:3300/lab/renovate-lab/pulls> (user `lab`, password
`renovate-lab-pw`). There are two PRs, plus a Dependency Dashboard issue:

1. **Update Chainguard images:** both `FROM` lines change, and the body has a table:
   `final | digest | 54479ac → <new>` and `stage | pinDigest | → <digest>`.
2. **Lock file maintenance:** `uv.lock` moves `requests` and `certifi` (and their
   dependencies) to the newest versions that `pyproject.toml` allows.

Things to point out in the PRs:

- Each image line keeps its tag: `python:latest@sha256:…`. The tag says what you meant,
  and the digest says what you tested.
- 🚦 **Automerge is off.** Turn it on for digest PRs once CI is trusted
  ([docs](https://docs.renovatebot.com/docker/#automerge-digest-updates)).
- Close a PR without merging and Renovate re-creates it on the next run. To skip an
  update, change the config.

## 5. Merge, build, run

```sh
./scripts/merge-and-build.sh
```

It merges both PRs, clones the result, builds it, and runs it with no network:

```
Merged PR 2
Merged PR 1
FROM cgr.dev/chainguard/python:latest-dev@sha256:… AS builder
FROM cgr.dev/chainguard/python:latest@sha256:…
requests 2.34.2, certifi 2026.11.20
```

(The versions will be newer when you run it.) In real life, CI runs on each PR and a
person reviews it before merging. That review step is the point.

## 6. Clean up

```sh
./scripts/forgejo-down.sh
```

## Using it for real

**Private images.** Images in your own org (`cgr.dev/<your-org>/python:3.11-dev`) need
credentials. Give Renovate a `hostRules` entry for `cgr.dev` with a pull token, passed
through environment variables, never committed. See `github/renovate-config.js` and
[Using Renovate with Chainguard Containers](https://www.chainguard.dev/docs/chainguard/containers/security-and-compliance/updating-containers/renovate).

**Version tags.** Using a tag from your org (`python:3.11`) instead of `latest` lets
Renovate do both jobs: move the digest every rebuild, and move patch and minor tags
within the stream. Majors stay off until you decide.

**GitHub Actions.** `github/renovate.yml` is a starting point for running Renovate on your
own runners. It hasn't been tested in GitHub. On github.com, the hosted
[Renovate GitHub App](https://github.com/apps/renovate) is the simpler path.

**GitLab CI.** `gitlab/` holds a `.gitlab-ci.yml` and `config.js` for a small project
that runs Renovate across your other projects. It includes the
[renovate-runner](https://gitlab.com/renovate-bot/renovate-runner) template (a CI
template, not a CI/CD Catalog component), runs on a pipeline schedule, and uses the
`full` image so the `uv.lock` PR works. The comments list the CI/CD variables to set.
It hasn't been tested in GitLab either.

**Chainguard Libraries.** If `uv.lock` resolves through Chainguard Libraries, Renovate
needs the same index and credentials uv uses, plus a host rule for
`libraries.cgr.dev`. Upstream releases are held for the 7-day cooldown, so a lock refresh
can lag PyPI by a week. See
[Using Dependabot and Renovate with Chainguard Libraries](https://support.chainguard.dev/hc/en-us/articles/53833840839067-Using-Dependabot-and-Renovate-with-Chainguard-Libraries)
and, if you swap pinned packages for Chainguard builds,
[`chainctl libraries update-hashes`](https://www.chainguard.dev/docs/platform/chainctl/chainctl-docs/chainctl_libraries_update-hashes).

## References

- [Renovate: Docker](https://docs.renovatebot.com/docker/) ·
  [digest pinning](https://docs.renovatebot.com/docker/#digest-pinning) ·
  [lock file maintenance](https://docs.renovatebot.com/configuration-options/#lockfilemaintenance) ·
  [uv / PEP 621](https://docs.renovatebot.com/modules/manager/pep621/)
- [Renovate GitHub Action](https://github.com/renovatebot/github-action) ·
  [renovate-runner for GitLab](https://gitlab.com/renovate-bot/renovate-runner) ·
  [Renovate: GitLab platform](https://docs.renovatebot.com/modules/platform/gitlab/)
- [Digestabot](https://www.chainguard.dev/docs/chainguard/containers/security-and-compliance/updating-containers/digestabot):
  Chainguard's GitHub Action that does the digest half with no extra service
