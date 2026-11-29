#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
ulimit -c 0
[[ "$(git rev-parse HEAD)" == "71a134bce58a22fb17a7a14f00799196c0c71a60" ]] || exit 2
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 71a134bce58a22fb17a7a14f00799196c0c71a60
git checkout 71a134bce58a22fb17a7a14f00799196c0c71a60 -- junixsocket-common/src/test/java/org/newsclub/net/unix/domain/SocketAddressTest.java || exit 2
git diff --quiet 71a134bce58a22fb17a7a14f00799196c0c71a60 -- junixsocket-common/src/test/java || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/junixsocket-common/src/test/java/org/newsclub/net/unix/NativeLibraryLoaderTest.java b/junixsocket-common/src/test/java/org/newsclub/net/unix/NativeLibraryLoaderTest.java
new file mode 100644
index 0000000..0000000
--- /dev/null
+++ b/junixsocket-common/src/test/java/org/newsclub/net/unix/NativeLibraryLoaderTest.java
@@ -0,0 +1,97 @@
+/*
+ * junixsocket
+ *
+ * Copyright 2009-2023 Christian Kohlschütter
+ *
+ * Licensed under the Apache License, Version 2.0 (the "License");
+ * you may not use this file except in compliance with the License.
+ * You may obtain a copy of the License at
+ *
+ *     http://www.apache.org/licenses/LICENSE-2.0
+ *
+ * Unless required by applicable law or agreed to in writing, software
+ * distributed under the License is distributed on an "AS IS" BASIS,
+ * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
+ * See the License for the specific language governing permissions and
+ * limitations under the License.
+ */
+package org.newsclub.net.unix;
+
+import static org.junit.jupiter.api.Assertions.assertThrows;
+import static org.junit.jupiter.api.Assumptions.assumeTrue;
+
+import java.io.File;
+import java.io.IOException;
+import java.lang.reflect.Constructor;
+import java.lang.reflect.InvocationTargetException;
+import java.lang.reflect.Method;
+import java.net.URL;
+import java.nio.file.Files;
+import java.nio.file.Path;
+import java.util.Locale;
+
+import org.junit.jupiter.api.Test;
+
+public class NativeLibraryLoaderTest {
+  @Test
+  public void testFallbackWhenUnsatisfiedLinkErrorMessageDoesNotContainPerm() throws Throwable {
+    assumeTrue(System.getProperty("os.name").startsWith("Linux"),
+        "This test exercises Linux native-library loading");
+
+    File tempDir = NativeLibraryLoader.tempDir();
+    assumeTrue(tempDir == null || (tempDir.isDirectory() && tempDir.canWrite()),
+        "The configured native-library temporary directory must be writable");
+
+    File invalidLibrary = File.createTempFile("libtmp",
+        System.mapLibraryName("junixsocket-invalid"), tempDir);
+    try {
+      Files.write(invalidLibrary.toPath(), new byte[] {0, 1, 2, 3});
+
+      UnsatisfiedLinkError loadError = assertThrows(UnsatisfiedLinkError.class,
+          () -> System.load(invalidLibrary.getAbsolutePath()));
+      assumeTrue(loadError.getMessage() != null
+          && !loadError.getMessage().toLowerCase(Locale.ROOT).contains("perm"),
+          "The test requires an UnsatisfiedLinkError message that does not contain 'perm'");
+
+      Object candidate = newClasspathLibraryCandidate(invalidLibrary.toURI().toURL());
+
+      Path missingHome = Files.createTempDirectory(invalidLibrary.getParentFile().toPath(),
+          "junixsocket-missing-home");
+      Files.delete(missingHome);
+
+      String originalUserHome = System.getProperty("user.home");
+      try {
+        System.setProperty("user.home", missingHome.toString());
+        assertThrows(IOException.class, () -> invokeLoad(candidate));
+      } finally {
+        if (originalUserHome == null) {
+          System.clearProperty("user.home");
+        } else {
+          System.setProperty("user.home", originalUserHome);
+        }
+      }
+    } finally {
+      Files.deleteIfExists(invalidLibrary.toPath());
+    }
+  }
+
+  private static Object newClasspathLibraryCandidate(URL library)
+      throws ReflectiveOperationException {
+    Class<?> candidateClass = Class.forName(
+        NativeLibraryLoader.class.getName() + "$ClasspathLibraryCandidate");
+    Constructor<?> constructor = candidateClass.getDeclaredConstructor(String.class, String.class,
+        String.class, URL.class);
+    constructor.setAccessible(true);
+    return constructor.newInstance("junixsocket-test", "junixsocket-test", "/test", library);
+  }
+
+  private static void invokeLoad(Object candidate) throws Throwable {
+    Method load = candidate.getClass().getDeclaredMethod("load");
+    load.setAccessible(true);
+    try {
+      load.invoke(candidate);
+    } catch (InvocationTargetException e) {
+      throw e.getCause();
+    }
+  }
+}
EOF_114329324912
mvn -B -o -ntp -Dstyle.color=never -Dretrolambda=false -Dignorant \
        -pl junixsocket-native-common,junixsocket-native-custom -am -DskipTests clean install || exit 2
: '>>>>> Start Test Output'
(
    mvn -B -o -ntp -Dstyle.color=never -Dretrolambda=false -pl junixsocket-common test -Dtest='org.newsclub.net.unix.domain.SocketAddressTest#testPort' &&
    mvn -B -o -ntp -Dstyle.color=never -Dretrolambda=false -pl junixsocket-common test -Dtest='org.newsclub.net.unix.NativeLibraryLoaderTest#testFallbackWhenUnsatisfiedLinkErrorMessageDoesNotContainPerm'
) | cat
: '>>>>> End Test Output'
git checkout 71a134bce58a22fb17a7a14f00799196c0c71a60 -- junixsocket-common/src/test/java/org/newsclub/net/unix/domain/SocketAddressTest.java || exit 2
rm -f -- junixsocket-common/src/test/java/org/newsclub/net/unix/NativeLibraryLoaderTest.java || exit 2
