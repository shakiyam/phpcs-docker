# TODO

- TODO#1 Rebuild the published image by running the CI workflow manually on main once Alpine v3.25 ships busybox >= 1.38.0-r12 (CVE-2026-124747) and sqlite-libs >= 3.54.1-r1 (CVE-2026-119586) for aarch64. CI and the scheduled scan check only amd64, so neither reports these. Skip the run if a later push already published an image with both fixes. Verify with `apk info -v` in the arm64 variant of the published image.

Next ID: TODO#2
