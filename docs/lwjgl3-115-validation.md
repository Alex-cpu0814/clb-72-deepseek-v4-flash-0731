# LWJGL #115 validation (2026-12-04)

The original Ant `all` target generates templates, compiles current Java/JNI sources, compiles tests, and runs TestNG. The evaluation script follows `docs/eval.sh.template`: restore Base-existing P2P files, apply the test patch, run the project tests, restore P2P files, and remove the added test source.

The new TestNG method `org.lwjgl.system.PointerInitializationTest::testPointerInitializationBeforeMemoryUtil` runs a fresh JVM and uses LWJGL's custom allocator interface to record Pointer fields during allocator construction. It does not replace production classes or use a custom JNI probe. The child has a 30-second timeout and its output is captured without blocking the timeout check.

The P2P methods `org.lwjgl.system.MemoryUtilTest::testAddress` and `org.lwjgl.system.APIBufferTest::testAlignment` both exist at Base `1fa5a394949cad836a104d8e5093f734d26ff8e1`. Neither the reference patch nor the test patch modifies those test files.

| Control | SWE-bench run ID | F2P passed | P2P passed | Test exit code | Skipped |
| --- | --- | --- | --- | --- | --- |
| Base | `lwjgl3-115-testng-20261204-r2-base` | 0/1 | 2/2 | 1 | 0 |
| Gold | `lwjgl3-115-testng-20261204-r2-gold` | 1/1 | 2/2 | 0 | 0 |

A separate offline Base run using the same evaluation script confirmed the failure detail: `Pointer size during allocator initialization expected [8] but found [0]`. The failure was not caused by a timeout or an unsupported allocation operation. The XML result formatter supplies a failing test-command status even though this old TestNG Ant task prints `BUILD SUCCESSFUL` after a test failure.

The image uses Temurin 8u502, Ant 1.10.12, GCC 11.4.0, Kotlin 1.0.0-beta-1103, and TestNG 6.8.21. It includes `libc6-dev` required by the original native build. The Kotlin compiler comes from JetBrains' official release archive with SHA256 `7636819143d5c7332f5fa5c29c1b7701c861ae6541e02a1ccae10af6ac90c980`. Docker reports an image size of approximately 870 MB.

Docker Hub repository: [yutu0814/sweb.eval.x86_64.lwjgl_1776_lwjgl3-115](https://hub.docker.com/r/yutu0814/sweb.eval.x86_64.lwjgl_1776_lwjgl3-115/tags).

- Published tags: `template-20261204` and `latest`.
- Both tags have index digest `sha256:74a84ccb82da3a336b9c6c30eebb50336d871d7a22d6c2d8ad86e43ef87229dd`.
- Linux/amd64 manifest digest: `sha256:84cadad02f0cf25fc61550a9809f1609e0e1e04628e8b585c5d348cef0b0e547`.
- Remote tag digests and a pull by index digest were verified before local image cleanup.
- Both task metadata image fields select the standard repository's `latest` tag.

The historical `model_patch.diff`, `run.log`, and `trajectory.json` remain archived experiment records and were not rerun or rewritten for this validation.
