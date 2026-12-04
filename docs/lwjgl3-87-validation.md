# LWJGL #87 validation (2026-12-04)

The original Ant `all` target generates templates, compiles current Java/JNI sources, compiles tests, and runs TestNG. The evaluation script follows `docs/eval.sh.template`: restore Base-existing P2P files, apply the test patch, run the project tests, restore P2P files, and remove the added test source.

The test patch adds `modules/core/src/test/java/org/lwjgl/system/DebugAllocatorTest.java`, containing two F2P methods, `testFreeNull` and `testAlignedFreeNull`. The class uses TestNG with `singleThreaded = true` and directly exercises the real project DebugAllocator. It checks that freeing NULL preserves an existing tracked allocation and that freeing that allocation restores the baseline. The evaluation JVM selects the system allocator.

The P2P methods `org.lwjgl.system.MemoryUtilTest::testAddress` and `org.lwjgl.system.APIBufferTest::testAlignment` both exist at Base `f40cd981a1ff81e3da603059a062728ee33ddf02`. Neither the reference patch nor the test patch modifies those test files. The new patch contains only the two F2P methods; P2P is selected from the existing project tests.

| Control | SWE-bench run ID | F2P passed | P2P passed | Test exit code | Skipped |
| --- | --- | --- | --- | --- | --- |
| Base | `lwjgl3-87-testng-20261204-base` | 0/2 | 2/2 | 1 | 0 |
| Gold | `lwjgl3-87-testng-20261204-gold` | 2/2 | 2/2 | 0 | 0 |

A separate offline Base run using the same evaluation script confirmed both failures came from `MemoryManage$DebugAllocator.untrack`, throwing `IllegalStateException: The memory address specified is not being tracked`. The XML result formatter supplies a failing test-command status even though this old TestNG Ant task prints `BUILD SUCCESSFUL` after test failures.

The image uses a digest-pinned Temurin JDK 8 base, Apache Ant 1.10.12, TestNG 6.8.21, and Kotlin 0.13.1513 as specified by this Base. Dependency versions and archive checksums are in the Dockerfile. Docker reports approximately 870 MB. The old Python test wrapper, manual javac probe, and OpenCL runtime requirement were removed.

Docker Hub repository: [yutu0814/sweb.eval.x86_64.lwjgl_1776_lwjgl3-87](https://hub.docker.com/r/yutu0814/sweb.eval.x86_64.lwjgl_1776_lwjgl3-87/tags).

- Published tags: `template-20261204` and `latest`.
- Both tags have index digest `sha256:0dc86765ccd3f91bb5c120e694d0f8f0dd0ca465fa0c8684af1ad6680a248d25`.
- Linux/amd64 manifest digest: `sha256:a01a0b152dc3da79d85b0b6161bdec292752f9a3d681953fcb0a35a6ce44e621`.
- Both remote tag digests and a pull by index digest were verified before local image cleanup.
- Both task metadata image fields select the standard repository's `latest` tag.

The historical `model_patch.diff`, `run.log`, and `trajectory.json` remain archived experiment records and were not rerun or rewritten for this validation.
