# Where things stand

> Last verified: 2026-12-04 · against: btxchain/btx release-0.34.18 @ e9efdc52 · owner role: state editor

This page holds the hub's living numbers. Every row gives a value, its source (a commit, a path, a PR number or a command you can run) and the day it was last checked. Other pages link here instead of repeating a number.

Labels: [read] = taken from a source; [tested] = a command was run for this page; [inferred] = judgement.

Two clocks run on this page:
- The branch and release rows (§1) follow the live repository. `tools/refresh-state.sh` prints fresh rows for them. `release-0.34.18` still moves and is not merged, so its rows hold as of 4 Dec 2026 (UTC): rerun §8 before you cite a head.
- The coverage rows (§3) were measured at `a5d1637f` on 14 Nov 2026; the baseline rows (§4) once, at `c6f9678d`. They change only when a new measured run is published. The weekly feed row at the top of §3 names its own commit.

## 1. Branches and releases

| Fact | Value | Source | Verified on |
|---|---|---|---|
| `main` head | `d442b682`, committed 28 Nov 2026, 12:51 UTC: the commit of tag `v0.34.17`. `release-0.34.17` was merged into `main` on 28 Nov (#714, merged 13:17 UTC), so that branch's head is the same commit [tested] | `git rev-parse origin/main origin/release-0.34.17 'v0.34.17^{commit}'`; `tools/refresh-state.sh`; #714 | 2026-12-04 |
| `release-0.34.16` head | `074dac16`, the commit of tag `v0.34.16`; the branch has not moved since 15 Nov. `main` is now 305 commits past it [tested] | `git rev-parse origin/release-0.34.16 'v0.34.16^{commit}'`; `git rev-list --count origin/release-0.34.16..origin/main` | 2026-12-04 |
| `release-0.34.18` head | As of 4 Dec 2026: `e9efdc52`, committed 4 Dec 2026, 14:01 UTC [tested]. The branch still moves: the maintainer posts each new head on #990 [read] | `TZ=UTC git log -1 --date=iso-strict-local --format='%h %cd' origin/release-0.34.18`; `tools/refresh-state.sh release-0.34.18` | 2026-12-04 |
| Release line vs `main` | As of 4 Dec: `release-0.34.18` is 166 commits ahead of `main`, 0 behind [tested] | `git rev-list --count origin/main..origin/release-0.34.18` and the reverse range; `tools/refresh-state.sh release-0.34.18` | 2026-12-04 |
| Where PRs go | All 122 PRs from #991 (29 Nov, 12:46 UTC) to #1119 (4 Dec, 11:21 UTC) target `release-0.34.18`, and all were open on 4 Dec [tested: the first parent of each PR's `refs/pull/<n>/merge` is a `release-0.34.18` commit that is not on `main`; state from the GitHub API, 4 Dec]. The merge refs of #930 to #989 are on `release-0.34.17`, which is now `main` [tested] | `git fetch origin '+refs/pull/*/merge:refs/pr-merge/*'`, then `git rev-parse refs/pr-merge/<n>^1` and `git merge-base --is-ancestor`; GitHub API `repos/btxchain/btx/issues` (`state`) | 2026-12-04 |
| How PRs land | The maintainer takes PRs onto `release-0.34.18` in rounds, as cherry-picks that keep their authors, posts each new head and what it took on #990 (his pull request for the branch, open and not merged) and leaves the PRs open [read: #990, 29 Nov to 4 Dec; tested: `git log --format=%an origin/main..origin/release-0.34.18` lists contributors as authors]. On 3 Dec: "The patches below are yours, cherry-picked with the original authors." [read] | #990 | 2026-12-04 |
| The `v0.34.18` tag | An annotated tag (object `50b06402`) on `12d49e6a`, committed 29 Nov, 12:16 UTC. It is on the release line, 133 commits before the 4 Dec head [tested]. It moved twice on 29 Nov before it settled there [read: #990, 29 Nov]. The published v0.34.18 archives are cut from that commit; on 4 Dec the maintainer wrote that they are unchanged [read: the release text; #990, 4 Dec] | `git rev-parse 'v0.34.18^{commit}'`; `git rev-list --count v0.34.18..origin/release-0.34.18` | 2026-12-04 |
| Latest release | `v0.34.18`, a **pre-release**, published 29 Nov 2026. Four assets: a Linux x86_64 archive, a Linux x86_64 CUDA 13 archive, `btx-release-manifest.json` and `SHA256SUMS`, which is not signed; the manifest's `signature_file` is null. No macOS or Windows archive. The release text: "It is not merged to `main`", and "ExactReplay of this commit was not run". It publishes no snapshot manifest, so `--preset miner` stops [read, tested] | [release page](https://github.com/btxchain/btx/releases/tag/v0.34.18); `tools/refresh-state.sh release-0.34.18` | 2026-12-04 |
| v0.34.18 system floor | The CPU binaries need GLIBC 2.38, GLIBCXX 3.4.32, CXXABI 1.3.15 and `awk`; Ubuntu 22.04, Debian 12 and EL9 cannot run them. `btx-qt` is not in the archives. The CPU archive's `libexec/btxd.real` embeds `12d49e6a`; the CUDA 13 build embeds no commit, carries `libcublasLt.so.13` and leaves `libcuda` on the host [read: release page; `doc/release-notes-0.34.18.md` at `e9efdc52`] | release page; release notes | 2026-12-04 |
| Open before v0.34.18 is final | As of 4 Dec, on #990: `release-0.34.18` is not merged; the v0.34.18 archives are still `12d49e6a`; checksums stay unsigned; ExactReplay was not run (stated for `48d534dc`, the head before `e9efdc52`). The maintainer asked for the stage-3 suites on MSVC and for regtest retests of the patches each author wrote ("Do not use real funds"). #1052 and #1107 stay off (§2) [read: #990, 3 and 4 Dec] | #990, 3 and 4 Dec | 2026-12-04 |
| `v0.34.17` | Since 28 Nov (13:18 UTC) an annotated tag (object `91fe9959`) on `d442b682`, the `main` head; on 23 Nov it pointed at `3808e2a9`, 71 commits earlier [tested]. GitHub still lists it as a **pre-release**: the CPU archive was rebuilt from `d442b682`, the CUDA 13 archive was not ("the archive on this page is the earlier cut") and embeds no commit; `SHA256SUMS` is not signed; ExactReplay of that commit was not run [read: release text] | [release page](https://github.com/btxchain/btx/releases/tag/v0.34.17); `git rev-parse 'v0.34.17^{commit}'`; `git rev-list --count 3808e2a9..d442b682` | 2026-12-04 |
| Latest full release | `v0.34.16`. The tag points at `074dac16` (tagged 15 Nov). Three assets: a Linux x86_64 archive, a Linux x86_64 CUDA 13 archive and `SHA256SUMS`, which is not signed; the archives were replaced on 15 Nov. No macOS or Windows archive [read, tested] | [release page](https://github.com/btxchain/btx/releases/tag/v0.34.16); `git rev-parse 'v0.34.16^{commit}'`; `tools/refresh-state.sh` | 2026-12-04 |
| v0.34.16 system floor | Both archives leave out `btx-qt` and `btx-atlas`, which need a newer glibc on that build; every bundled library is within GLIBC 2.38 [read] | v0.34.16 release notes | 2026-11-17 |
| macOS | `v0.34.15` (6 Oct 2026) is the newest full release with a macOS arm64 archive; v0.34.16, v0.34.17 and v0.34.18 have none [read] | [release page](https://github.com/btxchain/btx/releases/tag/v0.34.15) | 2026-12-04 |
| Other pre-releases | `v0.35.0-rc1` (13 Oct) and lab builds are listed on the releases page. This hub works against `release-0.34.18` [read] | [releases](https://github.com/btxchain/btx/releases) | 2026-12-04 |

## 2. What the release line takes

| Fact | Value | Source | Verified on |
|---|---|---|---|
| Frozen set | The maintainer (numair) on #464: the validation, fork-choice and MatMul-frontier entries stay out of `release-0.34.16`, and `src/validation.cpp` is unchanged [read] | #464, 11 Nov | 2026-11-12 |
| Since 15 Nov | The release branch is `release-0.34.17`. The maintainer on #714 (16 Nov): "The open pull requests through #792 that do not change consensus or a spend are on this branch as well." The later rounds (#793 to #808 and #809 to #816, 17 Nov) are noted the same way: "Authors are unchanged on the cherry-picks" [read] | #714, 16 and 17 Nov | 2026-11-17 |
| 20 to 22 Nov | The rounds on #714 took PRs as far as #930. Since 20 Nov the maintainer's words for what lands are: "The items that can land without a signature-format change or a block-connection change are on `release-0.34.17`" (#714, 20 Nov; the same on 21 Nov). What stayed off, with the reason given: PRs #896 and #898 change who qualifies (ModelNet evaluator admission); issue #909 stays open because covering the fields it names "is a signature-format choice"; keeping `btxd` up when SwapNet fails to start stays off, "A failed start still stops `btxd`" (all #714, 20 Nov). #911 stayed off "as opened" on 20 Nov and was taken on 21 Nov after it changed [read] | #714, 20 to 22 Nov | 2026-11-23 |
| Since 29 Nov | The release branch is `release-0.34.18`; #990 is the maintainer's pull request for it. Its description: "It does not change consensus, script, issuance, fork choice, or who qualifies", and open PRs are "read against the rule that payment, qualification, consensus, and spend stay as they are" [read: #990, description, unchanged on 5 Dec]. `doc/release-notes-0.34.18.md:3` carried the first quote up to `83a70751`. Since `32fe4143` (5 Dec) it reads "It does not change script, issuance, fork choice, or who qualifies", and line 5 names "One consensus restoration" (next row) [read: the file at `e9efdc52`, `83a70751` and `32fe4143`]. On 4 Dec: "The pulls updated on 4 December that stay outside consensus are on this branch". What stayed off, with the reason given: #1052 "changes the wallet's default spend signature inside the ML-DSA window"; #1107 "would make `send` and `sendall` sign the leaf named by `preferred_pq_algo`" (both #990, 4 Dec) [read]. On 5 Dec: "Still not on this branch: #1052 and #1107." [read: #990, 5 Dec] | #990, 29 Nov to 5 Dec; `git diff e9efdc52 32fe4143 -- doc/release-notes-0.34.18.md` | 2026-12-05 |
| 5 Dec | Two new heads, each posted on #990. `83a70751` (posted 16:25 UTC) is 43 commits after `e9efdc52` [tested: `git rev-list --count e9efdc52..83a70751`]. It adds cherry-picks with their authors, and the PRs stay open: the 33 PRs from #1120 to #1155 (#1135, #1150 and #1151 are issues), #1068, #1069 and the older #745, #748, #752 and #855; and two SwapNet commits of the maintainer's own [read: #990, 5 Dec, 16:25 UTC; tested: the commits in `e9efdc52..83a70751` against the PR titles and the commits on `refs/pull/<n>/head`]. `32fe4143` (posted 17:06 UTC) is one consensus commit of the maintainer's own. Its rule change is in `src/validation.cpp`; it also adds two test cases to `src/test/recovery_exit_chain_tests.cpp` and updates two docs [tested: `git show --stat 32fe4143`]. From height 125,000 through 134,999 every block is still recorded in the unshield-velocity window, and the cap is enforced only on a block that contains a shielded bundle. That is the rule those blocks were mined under, through v0.33.2. An exit that exceeds the cap is still rejected, and a node already past the window does not reorg. The release notes give the v0.33.3 check, which also applied the cap to a block with no bundle, as the reason a sync from genesis stopped at 126,978 [read: `doc/release-notes-0.34.18.md:5` at `32fe4143`; #990, 5 Dec, 17:06 UTC]. The condition is the same as in `9f125812`, the head of the closed #272 [tested: `git fetch origin refs/pull/272/head && git show 9f125812 32fe4143 -- src/validation.cpp`]. No v0.34.18 archive carries it: they are still `12d49e6a` [read: #990, 5 Dec; tested: `git grep -c 'block_has_shielded_bundle &&' 12d49e6a -- src/validation.cpp` finds nothing]. Merge to `main`, and any replacement of the archives, wait until the maintainer's sync from an empty data directory with `assumevalid=0` on `32fe4143` connects block 126,979 and continues. On 5 Dec at 17:06 UTC that sync was running; by 18:44 UTC #990 had no newer post from the maintainer and `main` was still `d442b682` [read: #990, 5 Dec; tested: `git ls-remote`]. For contributors: rebase onto the new head and recount (§8). Consensus findings still go the evidence route (next row) [inferred] | #990, 5 Dec; `git log --format='%h %an %s' e9efdc52..32fe4143`; `git show --stat 32fe4143` | 2026-12-05 |
| How this hub applies it | Changes to the rules in `src/validation.cpp`, `src/pow.cpp`, `src/consensus/`, `src/script/interpreter.cpp`, fork choice and download scheduling in `src/net_processing.cpp`, the attestation rules in `src/node/matmul_trusted_attestations.*`, and `src/matmul/` go to #464 as evidence items, not as pull requests into a release branch (`release-0.34.18` since 29 Nov). The attestation entry is this hub's own conservative reading [inferred]. A fix near these files that changes none of those rules can land: the PQ attestation lock order (#478, `c6a9bef1`) and the attestation blocklist extension (#583) did; both are in v0.34.16 [read: #464, 11 Nov; `git log` on the release line; tested: `git merge-base --is-ancestor c6a9bef1 v0.34.16`, the same for `4c7840e9`] | `06-pr-gate.md` §2; `07-lanes.md` (E-CONSENSUS) | 2026-12-04 |
| The five invited items | #464 named #309, #313, #333, #363 and #382 as non-consensus and said a new standalone PR is the way to bring each in. All five landed on 12 Nov, cherry-picked by the maintainer within hours of being opened: #579 (`d4012aea`), #583 (`4c7840e9`, an attestation blocklist extension), #580 (`f213e4d1`), #581 (`1c4da270`), #582 (`27c07c18`) [tested] | `git log -1 --format=%B <commit>` names each PR head as the cherry-pick source; compare with `git ls-remote https://github.com/btxchain/btx.git 'refs/pull/579/head' 'refs/pull/58[0-3]/head'` | 2026-11-12 |
| #464 now | Open [read: #464]. With the five non-consensus items landed, what is left on its list is the set the maintainer kept out of the release line [inferred]. On 15 Nov the maintainer answered there: "This list was taken against an older `release-0.34.16` and `btx-035/swarm`. `main` is now `074dac16`, and the 0.34.17 work is #714. The closed set from 2026-11-03 is not being replayed into this branch." [read]. Where evidence items go for 0.34.17 is not settled in this hub [inferred] | #464, 15 Nov | 2026-11-17 |

## 3. Coverage

> **Coverage is measured again.** The coverage build (`-DCMAKE_BUILD_TYPE=Coverage`) configures again since #578 landed on the release line on 12 Nov (commit `7051507b`). The fix shipped in v0.34.16 and is not in v0.34.15 (`476f3f23`). Measured on `swapnet-v2` at `a5d1637f` on 14 Nov, which contains the fix and is part of v0.34.16: product-code lines **67.4%** unit-only and **72.3%** unit + functional; branches **38.9%** and **42.6%**. In the coverage run 42 unit suites timed out and 14 of 220 functional scripts failed, and a test that is killed writes no data. The time budgets were shorter than in the 12 Nov run at `c6f9678d` (unit 2.5 h instead of 3 h, functional 100 min instead of 3 h), so the figures are floors and the comparison with that run is indicative. Reproduce it with the recipe in [`04-build-and-test.md` §5](04-build-and-test.md#5-coverage-gcc-linux).

| Fact | Value | Source | Verified on |
|---|---|---|---|
| Weekly unit coverage feed | The status page's operator publishes `https://network.btx-monitoring.com/api/v1/coverage.json` (job `CI-9-unit-weekly`, `schema_version` 1) every week since 22 Nov. On 4 Dec it showed `release-0.34.17` at `d442b682` (now `main`), measured 29 Nov, unit tests only, every figure a floor: product-code lines 47.8% in all, 71.3% without the 370 `matmul_v4_rc_stage3*` files, whose 191 suites it does not run. On 23 Nov it showed `7d65025b`, measured 22 Nov: 47.8% and 71.2% [read]. It has no run of `release-0.34.18` yet [read]. Its suite set differs from the runs below (unit + functional at `a5d1637f`), so the two are not compared one to one [inferred] | the feed (`branch`, `commit`, `measured_at`, `suite_set`, `method`) | 2026-12-04 |
| Fix on the release line | `7051507b` "cmake: build the coverage source mirror after the build only", cherry-picked from the #578 head `179fac37` [tested] | `git log -1 --format=%B 7051507b` | 2026-11-12 |
| Fix absent from v0.34.15 | `git merge-base --is-ancestor 7051507b v0.34.15` exits 1; v0.34.15 still runs `CoverageSanitize.cmake` at configure time (`CMakeLists.txt` line 666 and lines 670-675 at `476f3f23`). The fix is in v0.34.16, which is `main` since 15 Nov [tested] | the command; `git show 476f3f23:CMakeLists.txt`; `git merge-base --is-ancestor 7051507b v0.34.16` | 2026-11-17 |
| Build and tools | gcc 13.3, `-Og --coverage`, gcovr 8.8 [read] | `plan/MASTER-PLAN.md` §1.1 | 2026-11-15 |
| Unit run | 2,629 ctest entries: 2,583 passed, 42 timed out or were stopped by the unit time budget, 3 failed, 1 skipped [read] | `plan/MASTER-PLAN.md` §1.1 | 2026-11-15 |
| Functional run | 220 scripts of the `test_runner.py` default list: 204 passed, 2 skipped, 14 failed. None of the 14 stalled with "ExactReplay required"; on 12 Nov at `c6f9678d`, 48 of 82 failures did [read] | `plan/MASTER-PLAN.md` §1.1 | 2026-11-15 |
| Scope | Product code: 5,530 files, 625,368 lines. Functions: 77.7% unit-only, 82.7% unit + functional [read] | `plan/plan-data.json` (`coverage.overall`) | 2026-11-15 |

Line coverage per area, product code, at `a5d1637f` [read: `plan/MASTER-PLAN.md` §1.1, `plan/plan-data.json`]:

| Area | Unit | Unit + functional |
|---|---:|---:|
| consensus | 95.7 | 97.7 |
| `validation.cpp` | 77.0 | 79.8 |
| script | 80.8 | 81.3 |
| wallet | 37.4 | 63.0 |
| `net_processing.cpp` | 59.8 | 72.1 |
| other net | 52.7 | 77.3 |
| rpc | 52.0 | 76.5 |
| node | 72.7 | 81.9 |
| matmul (41 suites time out: not measured) | 63.9 | 63.9 |
| shielded | 72.1 | 76.9 |
| modelnet | 84.1 | 86.2 |
| pq | 92.7 | 92.7 |

- `peerman_tests` passed this time, in the retry pass; on 12 Nov it timed out and wrote no data. That is the main reason the unit-only figure for `net_processing.cpp` rose from 24.6 to 59.8 [inferred]; the file also changed between the two commits (next item) [read: plan §1.1].
- Functions never executed by the unit + functional runs (measured 12 Nov at `c6f9678d`); the 14 Nov run kept no trace data to recount them: consensus 68, `net_processing.cpp` 102, wallet 927, rpc 103, matmul verification 507 [read: plan §1.1].
- The 31 commits from `c6f9678d` to `4c7840e9` do not touch `src/validation.cpp`, `src/net_processing.cpp`, `src/pow.cpp`, `src/consensus/` or `src/script/interpreter.cpp` [tested: `git diff --stat c6f9678d 4c7840e9 -- <those paths>` prints nothing]. The coverage run is later: `a5d1637f` is 177 commits after `4c7840e9` [tested: `git rev-list --count 4c7840e9..a5d1637f`] and 48 commits before the v0.34.16 tag [tested: `git rev-list --count a5d1637f..v0.34.16`], and from `c6f9678d` to `a5d1637f`, of those paths only `src/net_processing.cpp` changed (155 lines added, 12 removed) [tested: `git diff --stat c6f9678d a5d1637f -- <those paths>`].
- Ratchet: the baseline only goes up. A later run states its commit and its suite set; a total that rose because more suites wrote data is not an improvement in tests.

## 4. Static and dynamic baselines

All numbers below are results, untriaged. Each one is a lead until someone reads the code and reproduces it on the live head. Measured at `c6f9678d` [read: `plan/MASTER-PLAN.md` §1.2-§1.3, `plan/plan-data.json` (`static`)].

| Tool | Baseline | Note | Verified on |
|---|---|---|---|
| ThreadSanitizer | 41 site pairs (247 reports, 8 classes: 5 in product code, 3 test-side) | clang 20 | 2026-11-12 |
| `-Wthread-safety` | 266 warnings | | 2026-11-12 |
| DEBUG_LOCKORDER | 1 lock-order inversion, wallet code | known; on the A-SHIELDED lane's list | 2026-11-12 |
| cppcheck 2.13 | 372 product-code results (26 errors) | | 2026-11-12 |
| CodeQL 2.27.4 | 260 product-code results outside the maintainability and documentation rules; 150 security-tagged, 133 of those in one class (file-system and environment trust) | | 2026-11-12 |
| clang-tidy (the repo's own `src/.clang-tidy`) | 1,033 warnings | | 2026-11-12 |

Each baseline may only shrink. Do not re-run these tools to "check" them; reuse the results and re-grep only the live head (`04-build-and-test.md` §6). Security-relevant findings go through GitHub private vulnerability reporting on `btxchain/btx`, never into a public issue, PR or chat.

## 5. Fuzzing

| Fact | Value | Source | Verified on |
|---|---|---|---|
| Targets in the source | 238 `FUZZ_TARGET(...)` definitions plus 33 `FUZZ_TARGET_DESERIALIZE(...)` instances under `src/` at `4c7840e9`; one more than at `c6f9678d` (#580 added `matmul_rc_admission_store`). One target is hidden from the list [tested] | `git grep -h -E '^FUZZ_TARGET\(' 4c7840e9 -- src \| wc -l`; `git grep -h 'FUZZ_TARGET_DESERIALIZE(' 4c7840e9 -- src/test/fuzz/deserialize.cpp \| grep -vc define` | 2026-11-12 |
| Targets in a build | Depends on build options (`WITH_MODELNET`, `ENABLE_WALLET`). The binary prints its own list, without hidden targets; that list is authoritative. Not run for this page [read: `src/test/fuzz/fuzz.cpp`, `src/test/fuzz/CMakeLists.txt`] | `PRINT_ALL_FUZZ_TARGETS_AND_ABORT=1 build_fuzz/bin/fuzz \| wc -l` | 2026-11-12 |
| The earlier count of 239 | A text count (the plan's first figure, corrected in `plan/MASTER-PLAN.md` §1.5): every line of a `.cpp` file under `src/` that contains `FUZZ_TARGET(`, which includes the one line inside the `FUZZ_TARGET_DESERIALIZE` macro. It is not a list of runnable targets [tested] | `git grep -h 'FUZZ_TARGET(' 4c7840e9 -- 'src/*.cpp' \| wc -l` | 2026-11-12 |
| ModelNet fuzz build | Does not link at default options; 7 targets have never run [read] | `plan/MASTER-PLAN.md` §1.5 | 2026-11-12 |
| Gaps | No target yet for several peer message families, the ML-KEM hybrid handshake, the helper dispatcher, model-file import or any BTX RPC [read] | `plan/MASTER-PLAN.md` §1.5 | 2026-11-12 |

## 6. Where the gates run

| Fact | Value | Source | Verified on |
|---|---|---|---|
| Upstream hosted CI | None for node validation, by policy: the repository "does not use GitHub-hosted CI for validation". The only workflow files on `release-0.34.18` (read at `e9efdc52`), and on `main` since v0.34.16, are three Atlas workflows: `atlas-native.yml` and `atlas-source.yml` run on pull requests that touch the Atlas tree, and `release-atlas-binaries.yml` runs only by hand (`workflow_dispatch`). v0.34.15 has only the README there [read] | `.github/workflows/README.md`; `git ls-tree --name-only e9efdc52 .github/workflows/`, the same on `main` (`d442b682`) and on `v0.34.15` | 2026-12-04 |
| Contributor gates | Run on contributor forks; every class PR links its fork run (fails before, passes after). The fork workflow ran on 12 Nov at `4c7840e9` and on 13 Nov at `88c9b49c`, red both times. Separately, the status page's operator publishes the results of nightly build and test runs on Linux, one per branch (its API calls the job CI-0; it is not the fork build matrix) [read, 18 Nov]. On 4 Dec it listed three branches, `release-0.34.16`, `release-0.34.17` and `release-0.34.18`, with runs from that night at `074dac16`, `d442b682` and `77dc086c`, none marked `stale` [read] | `plan/MASTER-PLAN.md` §4.1; `07-lanes.md` (I-CI); fork run list (GitHub API); `https://network.btx-monitoring.com/api/v1/ci.json` | 2026-12-04 |
| Agent rules upstream | `AGENTS.md` and `HUMANS.md` sit at the repo root. `AGENTS.md`: default posture is read-only unless the operator asked or a finite `AgentMandate` covers the action [read: lines 11-12] | `git show e9efdc52:AGENTS.md` | 2026-12-04 |

## 7. Operators and community infrastructure

| Fact | Value | Source | Verified on |
|---|---|---|---|
| Operator safe profile (G1) | Run `-modelnet=0`, `-natpmp=0` and `-swapnet=0` on any node that holds a wallet or a signer key. SwapNet is off by default in v0.34.16 and on from 0.34.17, where a failed SwapNet start stops `btxd` [read: `-swapnet` default 0 at `src/swapnet/node.cpp:96` on `074dac16` (v0.34.16); on `release-0.34.18` @ `e9efdc52`, default 1 at `src/swapnet/node.cpp:179` and `:194`, and the failed-start stop at `src/init.cpp:4650-4655`]. Review `-autoupdate` and decide whether to keep it: it is on by default on mainnet (next row) [read] | `plan/MASTER-PLAN.md` §4.4 | 2026-12-04 |
| Defaults behind it | On `main` and on the release line: `-modelnet` defaults to 1 when built with ModelNet; `-natpmp` defaults to 1; `-autoupdate` defaults to 1 on mainnet. On both, the `-autoupdate` help text adds: 0 when `-proxy` is set or `-onlynet` excludes IPv4 and IPv6 [read] | `src/init.cpp` (`-modelnet`, `-natpmp`, `-autoupdate` help texts) and `src/mapport.h` (`DEFAULT_NATPMP`) at `476f3f23` and `4c7840e9`; the same at `d442b682` (`main`) and `e9efdc52` (`src/init.cpp:653`, `:792`, `:901`; `src/mapport.h:10`) | 2026-12-04 |
| FastStart installer | Up to `d9a94804`, `contrib/faststart/btx-agent-setup.py` refused every link entry in an archive, and the packager hard-links `libexec/btx-guardd` to its `.real` file (`scripts/release/package_release_archive.py:829-832`). So the one-shot installer stopped with "unsupported link entry" on the published archives that carry that link: the v0.34.16 Linux CPU archive and both v0.34.17 Linux archives [read: #932]. The fix from #932 is on the release line as `b0edfbf4` (23 Nov): a hard link is accepted only when it names a regular file earlier in the archive, and symlinks and other links are still refused. A follow-up, `932a0238`, checks the required launchers before it replaces an install [read]. Both commits are in v0.34.17 (`d442b682`, `main`) and on `release-0.34.18` [tested: `git merge-base --is-ancestor`]. On 23 Nov the installer at `932a0238` extracted all four published Linux archives (v0.34.16 and v0.34.17, CPU and CUDA 13), and its unit test passed [tested: Linux x86_64]. The manual install steps are in `doc/btx-download-and-go.md` [read: `contrib/faststart/README.md:3-6`] | #932; `git show 932a0238:contrib/faststart/btx-agent-setup.py`; `git merge-base --is-ancestor b0edfbf4 d442b682` | 2026-12-04 |
| Network status | `https://network.btx-monitoring.com/api/v1/status.json`: supply, height and network metrics, measured from an archive node; run by this repository's maintainer [read] | this repo's `README.md` | 2026-11-12 |
| Snapshots | Daily datadir snapshot, checked and signed by a second node: [dr-chambre/btx-snapshots](https://github.com/dr-chambre/btx-snapshots) [read] | this repo's `site/content/community.yaml` | 2026-11-12 |
| Archive nodes | Two, run by the operator of the status page [read] | this repo's `README.md` ("Maintainer") | 2026-11-12 |

## 8. Check this page yourself

```bash
git clone https://github.com/btxchain/btx.git && cd btx
git fetch --force origin main release-0.34.16 release-0.34.17 release-0.34.18 --tags
git rev-parse origin/release-0.34.16 'v0.34.16^{commit}'               # the same commit twice
git rev-parse origin/main origin/release-0.34.17 'v0.34.17^{commit}'   # the same commit three times
TZ=UTC git log -1 --date=iso-strict-local --format='%h %cd' origin/release-0.34.18   # time in UTC
git rev-list --count origin/main..origin/release-0.34.18      # ahead
git rev-list --count origin/release-0.34.18..origin/main      # behind
git rev-parse --short=8 'v0.34.18^{commit}'                   # the prerelease tag
git rev-list --count v0.34.18..origin/release-0.34.18         # commits on the branch after the tag
git merge-base --is-ancestor 7051507b v0.34.16 && echo "coverage fix: in v0.34.16"
git merge-base --is-ancestor 7051507b v0.34.15 || echo "coverage fix: not in v0.34.15"
git grep -h -E '^FUZZ_TARGET\(' 4c7840e9 -- src | wc -l      # the section 5 count, at 4c7840e9
```

`--force` matters in a clone made before 28 Nov: the `v0.34.17` tag was moved then (and `v0.34.18` on 29 Nov), and without it `git fetch --tags` keeps the old tag and says it "would clobber existing tag".

If any line prints something other than the tables above, the page is stale. Stop citing the old value: open a pull request that updates the row, its "Verified on" date and the "Last verified" line at the top.

Refresh the head rows with `tools/refresh-state.sh` (it defaults to `release-0.34.18`); the coverage and baseline rows change only when a measured run is published and `plan/plan-data.json` is updated with its `measured_at`.
