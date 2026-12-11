# Qualification and release

## Local qualification

Run with Python 3.14, Evok 0.7.0 and uv 0.12.19 on PATH:

```sh
ev install --group native
ev env verify
ev exec python -W error::ResourceWarning -m unittest discover -s tests -v
python scripts/check_distribution.py --frontend ev --output-dir .pilot-reports/qualified --receipt .pilot-reports/distribution-receipt.json
```

The receipt requires a clean worktree and binds the qualified wheel and sdist
to the exact checked-out commit. If a merge creates a different commit, test
and record that commit separately. Reuse the same reviewed commit graph on the
mirrors instead of merging separately on each forge.

On compatible Linux x86_64, run `bash scripts/check_native.sh "$(command -v ev)" .pilot-reports/native`
to exercise the checked-in wheel lock, syntax, lint, coverage, and both
distribution installs. The independent distribution checker verifies
metadata, rebuilds the sdist, and tests both artifacts in clean environments.

The repository README uses relative internal links. PyPI uses
[`README-pypi.md`](../README-pypi.md), with absolute links to the public
GitHub mirror. The GitLab project requires sign-in, so no PyPI visitor link
uses it.

## Hosted verification is manual

- **GitHub:** use **Run workflow** on the intended ref for Checks or Native
  toolchain. Read the actual tested commit in the job. The release workflow
  can also invoke Checks as part of an explicitly dispatched run. Pushes, pull
  requests, and tags do not start these workflows on refs with this policy.
- **GitLab:** choose **Build → Pipelines → New pipeline** on the intended
  branch and play the blocking `verify` job. Push, MR, tag, API, and schedule
  events do not create this pipeline. It exercises the Linux native lock and
  independent unittest/distribution checks; the original macOS and Windows
  reference checks remain available on GitHub.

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
