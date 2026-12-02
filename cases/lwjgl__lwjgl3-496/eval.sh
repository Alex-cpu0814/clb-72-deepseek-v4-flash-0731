#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 2c8811383487cd827f375abdc534a5d40a174edc
git checkout 2c8811383487cd827f375abdc534a5d40a174edc -- modules/lwjgl/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java modules/lwjgl/core/src/test/java/org/lwjgl/system/dyncall/DynCallTest.java || exit 2
git apply -v - <<'CLB_TEST_PATCH' || exit 2
diff --git a/modules/lwjgl/llvm/src/test/java/org/lwjgl/llvm/CXStringTest.java b/modules/lwjgl/llvm/src/test/java/org/lwjgl/llvm/CXStringTest.java
new file mode 100644
--- /dev/null
+++ b/modules/lwjgl/llvm/src/test/java/org/lwjgl/llvm/CXStringTest.java
@@ -0,0 +1,35 @@
+package org.lwjgl.llvm;
+
+import org.lwjgl.system.MemoryStack;
+import org.testng.annotations.Test;
+
+import static org.lwjgl.llvm.ClangIndex.CXCursor_FunctionDecl;
+import static org.lwjgl.llvm.ClangIndex.clang_disposeString;
+import static org.lwjgl.llvm.ClangIndex.clang_getCString;
+import static org.lwjgl.llvm.ClangIndex.clang_getCursorKindSpelling;
+import static org.lwjgl.llvm.ClangIndex.nclang_getCString;
+import static org.lwjgl.system.MemoryStack.stackPush;
+import static org.lwjgl.system.MemoryUtil.NULL;
+import static org.lwjgl.system.MemoryUtil.memGetAddress;
+import static org.testng.Assert.assertEquals;
+import static org.testng.Assert.assertNotEquals;
+
+@Test
+public class CXStringTest {
+
+    public void testGetCString() {
+        try (MemoryStack stack = stackPush()) {
+            CXString string = CXString.callocStack(stack);
+            try {
+                clang_getCursorKindSpelling(CXCursor_FunctionDecl, string);
+
+                long expected = memGetAddress(string.address() + CXString.DATA);
+                assertNotEquals(expected, NULL);
+                assertEquals(nclang_getCString(string.address()), expected);
+                assertEquals(clang_getCString(string), "FunctionDecl");
+            } finally {
+                clang_disposeString(string);
+            }
+        }
+    }
+}
CLB_TEST_PATCH
: '>>>>> Start Test Output'
(
    rm -f -- bin/test/testng-results.xml || exit 2
    ant -noinput -propertyfile /opt/clb/lwjgl-llvm.properties all || exit 2
    bash /opt/clb/format-testng-results.sh bin/test/testng-results.xml /opt/clb/lwjgl-config/tests.xml
) | cat
: '>>>>> End Test Output'
git checkout 2c8811383487cd827f375abdc534a5d40a174edc -- modules/lwjgl/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java modules/lwjgl/core/src/test/java/org/lwjgl/system/dyncall/DynCallTest.java
rm -f -- modules/lwjgl/llvm/src/test/java/org/lwjgl/llvm/CXStringTest.java
