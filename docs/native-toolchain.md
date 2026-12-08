## Native toolchain qualification

The [native CI workflow](../.github/workflows/native.yml) exercises this checkout
through Wispsy Development Profile v1, with the published Evok 0.7.0,
Peaches 0.6.0, and Evok Build 0.1.1 wheels. The wheel selections are committed in
[the native lock snapshot](../.github/locks/native-python-3.14.lock). It verifies the development environment, runs Peaches syntax and
Wispsy Core v1 checks, executes the existing unittest suite with worker line
coverage, and independently installs both native build artifacts.
The reference [checks workflow](../.github/workflows/checks.yaml) continues to
validate the distribution and run the cross-platform unittest suite.
