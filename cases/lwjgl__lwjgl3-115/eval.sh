#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 1fa5a394949cad836a104d8e5093f734d26ff8e1
git checkout 1fa5a394949cad836a104d8e5093f734d26ff8e1 -- modules/core/src/test/java/org/lwjgl/system/APIBufferTest.java modules/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/modules/core/src/test/java/org/lwjgl/system/PointerInitializationTest.java b/modules/core/src/test/java/org/lwjgl/system/PointerInitializationTest.java
new file mode 100644
--- /dev/null
+++ b/modules/core/src/test/java/org/lwjgl/system/PointerInitializationTest.java
@@ -0,0 +1,111 @@
+/*
+ * Copyright LWJGL. All rights reserved.
+ * License terms: http://lwjgl.org/license.php
+ */
+package org.lwjgl.system;
+
+import org.testng.annotations.Test;
+
+import java.io.File;
+import java.nio.charset.StandardCharsets;
+import java.nio.file.Files;
+import java.nio.file.Path;
+import java.util.ArrayList;
+import java.util.List;
+import java.util.concurrent.TimeUnit;
+
+import static org.testng.Assert.*;
+
+@Test
+public class PointerInitializationTest {
+
+    public void testPointerInitializationBeforeMemoryUtil() throws Exception {
+        List<String> command = new ArrayList<String>();
+        command.add(new File(System.getProperty("java.home"), "bin/java").getPath());
+        command.add("-Djava.library.path=" + System.getProperty("java.library.path"));
+        for (String property : new String[] { "org.lwjgl.librarypath", "org.lwjgl.libname" }) {
+            String value = System.getProperty(property);
+            if (value != null) {
+                command.add("-D" + property + "=" + value);
+            }
+        }
+        command.add("-Dorg.lwjgl.system.allocator=" + RecordingAllocator.class.getName());
+        command.add("-cp");
+        command.add(System.getProperty("java.class.path"));
+        command.add(Probe.class.getName());
+
+        // Redirect to a file so reading output cannot block the timeout check.
+        Path output = Files.createTempFile("lwjgl-pointer-initialization-", ".log");
+        Process process = null;
+        try {
+            process = new ProcessBuilder(command)
+                .redirectErrorStream(true)
+                .redirectOutput(output.toFile())
+                .start();
+            assertTrue(process.waitFor(30, TimeUnit.SECONDS),
+                "Pointer initialization did not finish within 30 seconds");
+            String log = new String(Files.readAllBytes(output), StandardCharsets.UTF_8);
+            assertEquals(process.exitValue(), 0, log);
+        } finally {
+            if (process != null && process.isAlive()) {
+                process.destroyForcibly().waitFor();
+            }
+            Files.deleteIfExists(output);
+        }
+    }
+
+    public static class Probe {
+
+        public static void main(String[] args) {
+            int pointerSize = Pointer.POINTER_SIZE;
+            RecordingAllocator allocator = (RecordingAllocator)MemoryUtil.getAllocator();
+
+            assertTrue(pointerSize == 4 || pointerSize == 8);
+            assertEquals(allocator.pointerSize, pointerSize, "Pointer size during allocator initialization");
+            assertEquals(allocator.pointerShift, pointerSize == 8 ? 3 : 2);
+            assertEquals(allocator.bits32, pointerSize == 4);
+            assertEquals(allocator.bits64, pointerSize == 8);
+        }
+
+    }
+
+    public static class RecordingAllocator implements MemoryUtil.MemoryAllocator {
+
+        final int pointerSize = Pointer.POINTER_SIZE;
+        final int pointerShift = Pointer.POINTER_SHIFT;
+        final boolean bits32 = Pointer.BITS32;
+        final boolean bits64 = Pointer.BITS64;
+
+        @Override
+        public long malloc(long size) {
+            throw new UnsupportedOperationException();
+        }
+
+        @Override
+        public long calloc(long num, long size) {
+            throw new UnsupportedOperationException();
+        }
+
+        @Override
+        public long realloc(long ptr, long size) {
+            throw new UnsupportedOperationException();
+        }
+
+        @Override
+        public void free(long ptr) {
+            throw new UnsupportedOperationException();
+        }
+
+        @Override
+        public long aligned_alloc(long alignment, long size) {
+            throw new UnsupportedOperationException();
+        }
+
+        @Override
+        public void aligned_free(long ptr) {
+            throw new UnsupportedOperationException();
+        }
+
+    }
+
+}
EOF_114329324912
: '>>>>> Start Test Output'
(
    rm -f -- bin/HTML/tests/testng-results.xml || exit 2
    ant -noinput -propertyfile /opt/clb/lwjgl-pointer.properties all || exit 2
    bash /opt/clb/format-testng-results.sh bin/HTML/tests/testng-results.xml /opt/clb/lwjgl-config/tests.xml
) | cat
: '>>>>> End Test Output'
git checkout 1fa5a394949cad836a104d8e5093f734d26ff8e1 -- modules/core/src/test/java/org/lwjgl/system/APIBufferTest.java modules/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java
rm -f -- modules/core/src/test/java/org/lwjgl/system/PointerInitializationTest.java
