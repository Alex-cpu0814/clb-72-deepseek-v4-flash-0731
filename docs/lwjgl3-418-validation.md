# LWJGL #418 validation (2026-12-03)

The project's original Ant `all` target generates and compiles the current Java/JNI sources, compiles tests, and executes TestNG. The evaluation script follows `docs/eval.sh.template`, restores the two Base-existing P2P source files before and after evaluation, and removes the added regression test afterward.

The test patch adds one F2P method, `org.lwjgl.openvr.VRCompositorTest::testWaitGetPosesWithoutGamePoseArray`. Its callback verifies the nullable game-pose argument and the non-null argument path within the same test method. The two P2P methods, `org.lwjgl.system.MemoryUtilTest::testAddress` and `org.lwjgl.system.dyncall.DynCallTest::testDynCall`, exist at Base `2c007161cff7ba12023ae48dd28a7856c0c6da3d`; their source files are unchanged by both the reference patch and the test patch.

| Control | SWE-bench run ID | F2P passed | P2P passed | Test exit code | Skipped |
| --- | --- | --- | --- | --- | --- |
| Base | `lwjgl3-418-slim-20261203-base` | 0/1 | 2/2 | 1 | 0 |
| Gold | `lwjgl3-418-slim-20261203-gold` | 1/1 | 2/2 | 0 | 0 |

The image uses Temurin JDK 8, Apache Ant 1.10.12, and GCC 11. The unnecessary JDK 11, Clang, and libffi development packages were removed. Docker-reported image size decreased from 2.17 GB to 1.06 GB. Project Java/JNI outputs are compiled during evaluation; only third-party dyncall static libraries are prepared when building the image.

Docker Hub repository: [yutu0814/sweb.eval.x86_64.lwjgl_1776_lwjgl3-418](https://hub.docker.com/r/yutu0814/sweb.eval.x86_64.lwjgl_1776_lwjgl3-418/tags).

- Published tags: `template-20261203` and `latest`.
- Both tags have index digest `sha256:8da8dba3fa8f28f57b250dd07ca1d16dea70e85f1ce040d4337593f7d2e170ba`.
- Linux/amd64 manifest digest: `sha256:fc1b1bc40500823c567b2410d084083f9c9aabe78628c81d4b7da310a7dd1c5d`.
- Remote manifests and a pull by index digest were verified before removing the local task images.
- Both `image` and `rebuilt_image` in the published task metadata select the standard repository's `latest` tag.

The historical `model_patch.diff`, `run.log`, and `trajectory.json` remain archived experiment records and were not rerun or rewritten for this validation.
