# JEP #79 validation (2026-12-06)

The Dockerfile retains the digest-pinned CentOS 7.9 base, Anaconda 2.4.1 / Python 3.5.1, and JDK 8 required to reproduce this allocator failure. It checks out Base `9eeb14c4c8b2d0e49feece90a6e330826b49c7dd` and does not precompile JEP. The original `python setup.py build` command compiles current Java/JNI sources during evaluation.

The test patch adds only `tests/test_pyembed_version.py`. Standard Python unittest runs outside the JVM and launches the project's `jep.Run` entry point in a child process. The child executes the same test file as a startup smoke script, without recursively running unittest. A nonzero child exit fails the actual unittest assertion; the timeout is 60 seconds. Linux allocator checking applies only to the child environment. No SWE-bench source changes or synthesized pass/fail log lines are used.

| Control | SWE-bench run ID | F2P passed | Test exit code | Skipped |
| --- | --- | --- | --- | --- |
| Base | `jep-79-final-20261206-base` | 0/1 | 1 | 0 |
| Gold | `jep-79-final-20261206-gold` | 1/1 | 0 | 0 |

Both reports record successful patch application and `infra_failure: false`. On Base, the Java child aborts with signal 6 and the stack identifies `pyembed_version_unsafe` with a glibc invalid-pointer error. The outer unittest process remains alive and reports the target test as failed. Gold starts and closes normally, and the same test passes.

`PASS_TO_PASS` is intentionally empty. The prior in-JVM test driver aborts on Base before its selected tests execute. Additional existing Java tests, `TestPreInitVariables` and `TestSharedModules`, also abort on Base and pass on Gold, so they cannot be counted as P2P. The metadata makes no claim of regression coverage from unexecuted tests.

The evaluation script follows `docs/eval.sh.template`, including its `EOF_114329324912` delimiter. Since the patch only adds one test file and does not modify existing project tests or runners, it removes that file afterward and has no tracked test files to restore. Logs are parsed by the existing unittest-compatible `parse_log_django` parser.

Docker Hub repository: [yutu0814/sweb.eval.x86_64.ninia_1776_jep-79](https://hub.docker.com/r/yutu0814/sweb.eval.x86_64.ninia_1776_jep-79/tags).

- Published tags: `template-20261206` and `latest`.
- Both tags have index digest `sha256:8ff4c3040534264f59eb95b985fc7023b9309c39b189408f6589cfa8af5bc887`.
- Linux/amd64 manifest digest: `sha256:1283ce14032c5017c850ab0e5861bd8c5d41d912b9b0766b2b96a08c3e19a280`.
- The old latest is retained as `backup-before-template-20261206-e45dd2368e55`, with index digest `sha256:e45dd2368e5518d791d0078c86c88cfb1bd4bb4656177b0ba43f2b9405f3c597`.
- Remote tag digests and a pull by index digest were verified before local image cleanup.
- Both task metadata image fields select the standard repository's `latest` tag.

The historical `model_patch.diff`, `run.log`, and `trajectory.json` remain archived experiment records and were not rerun or rewritten for this validation.
