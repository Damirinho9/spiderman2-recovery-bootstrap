# Spider-Man 2 recovery bootstrap

Public, secret-free bootstrap for the private `Damirinho9/spiderman2-recovery` recovery workflow.

This repository contains no recovered game data, tokens, cookies or private recovery manifests.

The bootstrap is designed to run only from stock WinRE where `SystemDrive=X:`. It stages everything under the RAM-backed `X:` drive, obtains GitHub CLI from the official GitHub release with a pinned SHA-256, uses GitHub device authentication with `GH_CONFIG_DIR` on `X:`, downloads a pinned private recovery entrypoint, and hands off to it.

See `ENTRYPOINT.md` for the single command intended to be typed in WinRE.

Safety properties:

- refuses to run outside WinRE `X:`;
- does not write tools or credentials to C:;
- does not modify BCD, WinRE WIM or partitions;
- does not contain a GitHub token;
- main recovery repository remains private;
- private entrypoint is pinned to a specific Git commit and Git blob SHA;
- network failure stops before the forensic scan begins.
