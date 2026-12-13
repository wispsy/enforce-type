# Qualification and release

## Local qualification

Run the same entry point both forges use from a clean checkout with CPython 3.14:

```sh
python scripts/verify.py
```

This uses the supplied interpreter to bootstrap hash-pinned Evok and Evok Build.
Evok installs the platform's locked Peaches environment, checks its integrity,
and builds the wheel and sdist. Peaches runs syntax, lint, and tests with line
coverage. The distribution check validates metadata, compares a source rebuild,
and tests both artifacts in independent Python venvs.

The receipt binds the tested commit and artifact digests. A merge commit must
have its own result. Compare the same SHA across mirrors instead of merging
separately on each forge. Independent tools such as uv, pytest, and Ruff are
local/on-prem comparators, not alternate CI backends or project dependencies.

The repository README uses relative internal links. PyPI uses
[`README-pypi.md`](../README-pypi.md), with absolute links to the public
GitHub mirror. The GitLab project requires sign-in, so no PyPI visitor link
uses it.

## Hosted verification is manual

- **GitHub:** use **Run workflow** on the intended ref for CI 🍑. Read the actual tested commit in the job. The release workflow
  can also invoke Checks as part of an explicitly dispatched run. Pushes, pull
  requests, and tags do not start these workflows on refs with this policy.
- **GitLab:** choose **Build → Pipelines → New pipeline** on the intended
  branch and play the blocking `CI 🍑` job. Push, MR, tag, API, and schedule
  events do not create this pipeline. It exercises the Linux native lock and
  independent unittest/distribution checks; the macOS and Windows
  verification jobs are available on GitHub.

The committed workflows do not change branch protections, merge checks,
runners or publisher settings. Before applying the policy, confirm that
existing required checks can be satisfied without an automatic MR/PR
pipeline. Do not disable them simply to bypass a merge gate. Refs with an
older workflow still follow that older configuration. For the first sync
to a mirror that still has automatic workflows, review old refs and use
GitHub's documented `[skip ci]` commit message for push/PR events; do not
push old tags or relax protections. Manual dispatch remains possible.
See [GitHub's skip rules](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/skip-workflow-runs).

## GitHub release requires separate opt-in

GitLab does not publish. A future GitHub release requires a new version,
explicit authorization, and an immutable protected tag on reviewed main.
Tag creation alone does not invoke this workflow on a ref with this policy.

Dispatch **Release** on the exact tag. Leave `publish` false for
qualification only. The manual `publish` input must be true on a
protected tag for the upload job to run, and the existing `pypi`
environment restrictions still apply. The checkout must be on main's
history, the tag must match package metadata, the upload job checks exact
artifact digests against the tested commit, and the existing PyPI version
is refused rather than overwritten. Only the publish job has OIDC
permission; never rebuild distributions between verification and upload.

After an authorized release, verify registry URLs and actual downloaded
hashes against the receipt and install in a fresh environment. The current
pilot retains version 0.2.0; it is not a release.
