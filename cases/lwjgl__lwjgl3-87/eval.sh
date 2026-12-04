#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff f40cd981a1ff81e3da603059a062728ee33ddf02
git checkout f40cd981a1ff81e3da603059a062728ee33ddf02 -- modules/core/src/test/java/org/lwjgl/system/APIBufferTest.java modules/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/modules/core/src/test/java/org/lwjgl/system/DebugAllocatorTest.java b/modules/core/src/test/java/org/lwjgl/system/DebugAllocatorTest.java
new file mode 100644
--- /dev/null
+++ b/modules/core/src/test/java/org/lwjgl/system/DebugAllocatorTest.java
@@ -0,0 +1,57 @@
+package org.lwjgl.system;
+
+import org.lwjgl.system.MemoryManage.DebugAllocator;
+import org.lwjgl.system.MemoryUtil.MemoryAllocationReport;
+import org.testng.annotations.Test;
+
+import static org.lwjgl.system.MemoryUtil.*;
+import static org.testng.Assert.*;
+
+@Test(singleThreaded = true)
+public class DebugAllocatorTest {
+
+    private final DebugAllocator allocator = new DebugAllocator(MemoryManage.getInstance());
+
+    public void testFreeNull() {
+        long before = trackedBytes();
+        long address = allocator.malloc(32);
+        assertTrue(address != NULL);
+        try {
+            assertEquals(trackedBytes(), before + 32);
+            allocator.free(NULL);
+            allocator.free(NULL);
+            assertEquals(trackedBytes(), before + 32);
+        } finally {
+            allocator.free(address);
+        }
+        assertEquals(trackedBytes(), before);
+    }
+
+    public void testAlignedFreeNull() {
+        long before = trackedBytes();
+        long address = allocator.aligned_alloc(16, 32);
+        assertTrue(address != NULL);
+        try {
+            assertEquals(trackedBytes(), before + 32);
+            allocator.aligned_free(NULL);
+            assertEquals(trackedBytes(), before + 32);
+        } finally {
+            allocator.aligned_free(address);
+        }
+        assertEquals(trackedBytes(), before);
+    }
+
+    private static long trackedBytes() {
+        final long thread = Thread.currentThread().getId();
+        final long[] bytes = { 0L };
+        DebugAllocator.report(new MemoryAllocationReport() {
+            @Override
+            public void invoke(long memory, long threadId, String threadName, StackTraceElement... stacktrace) {
+                if (threadId == thread) {
+                    bytes[0] += memory;
+                }
+            }
+        });
+        return bytes[0];
+    }
+}
EOF_114329324912
: '>>>>> Start Test Output'
(
    rm -f -- bin/HTML/tests/testng-results.xml || exit 2
    ant -noinput -propertyfile /opt/clb/lwjgl-debug-allocator.properties all || exit 2
    bash /opt/clb/format-testng-results.sh bin/HTML/tests/testng-results.xml /opt/clb/lwjgl-config/tests.xml
) | cat
: '>>>>> End Test Output'
git checkout f40cd981a1ff81e3da603059a062728ee33ddf02 -- modules/core/src/test/java/org/lwjgl/system/APIBufferTest.java modules/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java
rm -f -- modules/core/src/test/java/org/lwjgl/system/DebugAllocatorTest.java
