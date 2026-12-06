#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 427e278dc2402aca025cacd58a80eb4eaa8c4832
git checkout 427e278dc2402aca025cacd58a80eb4eaa8c4832 -- modules/lwjgl/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/modules/lwjgl/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java b/modules/lwjgl/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java
index b187f5489..36f8a1673 100644
--- a/modules/lwjgl/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java
+++ b/modules/lwjgl/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java
@@ -11,6 +11,7 @@ import org.testng.annotations.*;
 import java.nio.*;
 import java.nio.charset.*;
 import java.util.*;
+import java.util.function.*;
 
 import static org.lwjgl.system.Checks.*;
 import static org.lwjgl.system.MemoryUtil.*;
@@ -234,6 +235,54 @@ public class MemoryUtilTest {
         }
     }
 
+    public void testTextDecoding() {
+        testTextDecoding(MemoryUtil::memASCII, MemoryUtil::memASCII, MemoryUtil::memASCII, 1);
+        testTextDecoding(MemoryUtil::memUTF8, MemoryUtil::memUTF8, MemoryUtil::memUTF8, 1);
+        testTextDecoding(MemoryUtil::memUTF16, MemoryUtil::memUTF16, MemoryUtil::memUTF16, 2);
+    }
+
+    @FunctionalInterface
+    private interface TextEncoder {
+        ByteBuffer apply(String text, boolean nullTerminated);
+    }
+
+    @FunctionalInterface
+    private interface TextDecoder {
+        String apply(ByteBuffer buffer, int length, int offset);
+    }
+
+    private static void testTextDecoding(TextEncoder encoder, Function<ByteBuffer, String> decoder, TextDecoder decoderUnsafe, int bpc) {
+        ByteBuffer encoded = encoder.apply("one two three", false);
+
+        assertEquals(encoded.position(), 0);
+        assertEquals(encoded.remaining(), 13 * bpc);
+
+        encoded.limit(13 * bpc);
+        encoded.position(0 * bpc);
+        assertEquals(decoder.apply(encoded), "one two three");
+
+        encoded.limit(3 * bpc);
+        encoded.position(0 * bpc);
+        assertEquals(decoder.apply(encoded), "one");
+
+        encoded.limit(7 * bpc);
+        encoded.position(4 * bpc);
+        assertEquals(decoder.apply(encoded), "two");
+
+        encoded.limit(13 * bpc);
+        encoded.position(8 * bpc);
+        assertEquals(decoder.apply(encoded), "three");
+
+        encoded.clear();
+
+        assertEquals(decoderUnsafe.apply(encoded, 13, 0 * bpc), "one two three");
+        assertEquals(decoderUnsafe.apply(encoded, 3, 0 * bpc), "one");
+        assertEquals(decoderUnsafe.apply(encoded, 3, 4 * bpc), "two");
+        assertEquals(decoderUnsafe.apply(encoded, 5, 8 * bpc), "three");
+
+        memFree(encoded);
+    }
+
     public void testUTF8() {
         // null-termination
         ByteBuffer bytes = memUTF8("");
EOF_114329324912
(C_INCLUDE_PATH=/testbed/modules/lwjgl/core/src/main/c/dyncall \
    ant -Dbuild.offline=true \
        -Dbinding.assimp=false -Dbinding.bgfx=false -Dbinding.egl=false \
        -Dbinding.glfw=false -Dbinding.jawt=false -Dbinding.jemalloc=false \
        -Dbinding.lmdb=false -Dbinding.lz4=false -Dbinding.nanovg=false \
        -Dbinding.nfd=false -Dbinding.nuklear=false -Dbinding.odbc=false \
        -Dbinding.openal=false -Dbinding.opencl=false -Dbinding.opengl=false \
        -Dbinding.opengles=false -Dbinding.openvr=false -Dbinding.par=false \
        -Dbinding.remotery=false -Dbinding.rpmalloc=false -Dbinding.sse=false \
        -Dbinding.stb=false -Dbinding.tinyexr=false -Dbinding.tinyfd=false \
        -Dbinding.tootle=false -Dbinding.vma=false -Dbinding.vulkan=false \
        -Dbinding.xxhash=false -Dbinding.yoga=false -Dbinding.zstd=false \
        compile-templates compile && \
    mkdir -p bin/classes/test && \
    javac -cp "bin/classes/lwjgl/core:bin/libs/java/jsr305.jar:bin/libs/java/testng.jar" \
        -d bin/classes/test \
        modules/lwjgl/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java) || exit 2
: '>>>>> Start Test Output'
(java -ea -Dorg.lwjgl.util.Debug=true -Dorg.lwjgl.util.DebugAllocator=true \
    -Djava.library.path="bin/libs:bin/libs/linux/x64" \
    -cp "bin/classes/lwjgl/core:bin/classes/test:bin/libs/java/testng.jar:bin/libs/java/jcommander.jar" \
    org.testng.TestNG -verbose 2 -testclass org.lwjgl.system.MemoryUtilTest 2>&1 \
    | sed -E 's/^(PASSED|FAILED|SKIPPED): ([A-Za-z0-9_]+).*/\1 org.lwjgl.system.MemoryUtilTest.\2/') | cat
: '>>>>> End Test Output'
git checkout 427e278dc2402aca025cacd58a80eb4eaa8c4832 -- modules/lwjgl/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java
