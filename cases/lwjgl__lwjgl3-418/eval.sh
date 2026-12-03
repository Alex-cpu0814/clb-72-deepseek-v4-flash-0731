#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 2c007161cff7ba12023ae48dd28a7856c0c6da3d
git checkout 2c007161cff7ba12023ae48dd28a7856c0c6da3d -- modules/lwjgl/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java modules/lwjgl/core/src/test/java/org/lwjgl/system/dyncall/DynCallTest.java || exit 2
git apply -v - <<'CLB_TEST_PATCH' || exit 2
diff --git a/modules/lwjgl/openvr/src/test/java/org/lwjgl/openvr/VRCompositorTest.java b/modules/lwjgl/openvr/src/test/java/org/lwjgl/openvr/VRCompositorTest.java
new file mode 100644
--- /dev/null
+++ b/modules/lwjgl/openvr/src/test/java/org/lwjgl/openvr/VRCompositorTest.java
@@ -0,0 +1,73 @@
+package org.lwjgl.openvr;
+
+import org.lwjgl.PointerBuffer;
+import org.lwjgl.system.Callback;
+import org.lwjgl.system.CallbackI;
+import org.lwjgl.system.MemoryStack;
+import org.testng.annotations.Test;
+
+import static org.lwjgl.openvr.VRCompositor.VRCompositor_WaitGetPoses;
+import static org.lwjgl.system.MemoryStack.stackPush;
+import static org.lwjgl.system.MemoryUtil.NULL;
+import static org.lwjgl.system.MemoryUtil.memAddress;
+import static org.lwjgl.system.dyncall.DynCallback.dcbArgInt;
+import static org.lwjgl.system.dyncall.DynCallback.dcbArgPointer;
+import static org.testng.Assert.assertEquals;
+
+@Test(singleThreaded = true)
+public class VRCompositorTest {
+
+    public void testWaitGetPosesWithoutGamePoseArray() {
+        try (MemoryStack stack = stackPush()) {
+            TrackedDevicePose.Buffer renderPoses = TrackedDevicePose.callocStack(3, stack);
+            TrackedDevicePose.Buffer gamePoses = TrackedDevicePose.callocStack(2, stack);
+            renderPoses.position(1);
+            gamePoses.position(1);
+
+            long[] arguments = new long[4];
+            int[] calls = new int[1];
+            OpenVR.IVRCompositor previous = OpenVR.VRCompositor;
+
+            CallbackI.I callback = new CallbackI.I() {
+                @Override
+                public String getSignature() {
+                    return Callback.__stdcall("pipi)i");
+                }
+
+                @Override
+                public int callback(long args) {
+                    arguments[0] = dcbArgPointer(args);
+                    arguments[1] = dcbArgInt(args);
+                    arguments[2] = dcbArgPointer(args);
+                    arguments[3] = dcbArgInt(args);
+                    calls[0]++;
+                    return 0;
+                }
+            };
+
+            long address = callback.address();
+            try {
+                PointerBuffer table = stack.callocPointer(43);
+                table.put(2, address);
+                OpenVR.VRCompositor = new OpenVR.IVRCompositor(memAddress(table));
+
+                assertEquals(VRCompositor_WaitGetPoses(renderPoses, null), 0);
+                assertEquals(calls[0], 1);
+                assertEquals(arguments[0], renderPoses.address());
+                assertEquals(arguments[1], (long)renderPoses.remaining());
+                assertEquals(arguments[2], NULL);
+                assertEquals(arguments[3], 0L);
+
+                assertEquals(VRCompositor_WaitGetPoses(renderPoses, gamePoses), 0);
+                assertEquals(calls[0], 2);
+                assertEquals(arguments[0], renderPoses.address());
+                assertEquals(arguments[1], (long)renderPoses.remaining());
+                assertEquals(arguments[2], gamePoses.address());
+                assertEquals(arguments[3], (long)gamePoses.remaining());
+            } finally {
+                OpenVR.VRCompositor = previous;
+                Callback.free(address);
+            }
+        }
+    }
+}
CLB_TEST_PATCH
: '>>>>> Start Test Output'
(
    rm -f -- bin/test/testng-results.xml || exit 2
    ant -noinput -propertyfile /opt/clb/lwjgl-openvr.properties all || exit 2
    bash /opt/clb/format-testng-results.sh bin/test/testng-results.xml /opt/clb/lwjgl-config/tests.xml
) | cat
: '>>>>> End Test Output'
git checkout 2c007161cff7ba12023ae48dd28a7856c0c6da3d -- modules/lwjgl/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java modules/lwjgl/core/src/test/java/org/lwjgl/system/dyncall/DynCallTest.java
rm -f -- modules/lwjgl/openvr/src/test/java/org/lwjgl/openvr/VRCompositorTest.java
