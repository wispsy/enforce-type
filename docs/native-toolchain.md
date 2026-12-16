# CI 🍑 verification

Both forges call [the same verification script](../scripts/verify.py).
GitHub provides CPython through its pinned setup action; GitLab uses a
Python 3.14 container. Evok 0.7.0 manages the project environment after
Python is available. It does not install CPython itself.

Verification is manual, so a successful run for an old commit does not
describe today's branch tip. The README badge indicates the trigger policy,
not a passing result. A run's `verification.json` records the exact commit,
OS and architecture, Python version, and wheel lock hash. Artifact checks
also emit the exact distribution digests. See [how to run it](releasing.md).

Evok Build 0.1.1 builds the distributions. Peaches 0.7.0 runs syntax, lint,
and tests using [the checked-in wheel locks](../.ci/locks/). The installed
wheel and sdist are checked in fresh venvs outside the repo.

## Private PR qualification

Maintainers can request a separate artifact qualification on the private
Ubuntu, macOS, and Windows runners after reviewing the exact PR commit.
The **Private runner qualification** status applies only to that commit.
A new push needs a new qualification. If the merge creates a new commit,
qualify that commit separately before reporting a result on `main`.

This status does not replace the Peaches checks or the release workflow.
The runners never start automatically when a PR opens or changes.
