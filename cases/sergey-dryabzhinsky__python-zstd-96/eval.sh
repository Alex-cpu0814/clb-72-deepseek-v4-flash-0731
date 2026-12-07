#!/bin/bash
set -uo pipefail
ulimit -c 0

fail() {
    printf '%s\n' '>>>>> Tests Errored' "$1" >&2
    exit 2
}

cd /testbed || fail 'Cannot enter /testbed'
[[ "$(git rev-parse HEAD)" == "a542fd7c8de0c081c0e563940ece5510b71e3c35" ]] || fail 'Unexpected Base commit'
git checkout a542fd7c8de0c081c0e563940ece5510b71e3c35 -- tests/base.py tests/test_compress.py || fail 'Test file restoration failed'
git apply --whitespace=nowarn - <<'EOF_114329324912' || fail 'Test patch application failed'
diff --git a/tests/base.py b/tests/base.py
index 043477a..c858360 100644
--- a/tests/base.py
+++ b/tests/base.py
@@ -40,10 +40,10 @@ if sys.hexversion >= 0x03000000:
 
 class BaseTestZSTD(unittest.TestCase):
 
-    VERSION = "1.5.4"
-    VERSION_INT = 10504
+    VERSION = "1.5.5"
+    VERSION_INT = 10505
     VERSION_INT_MIN = 1 * 100*100 + 0 * 1*100 + 0
-    PKG_VERSION = "1.5.4.1"
+    PKG_VERSION = "1.5.5.1"
 
     def helper_version(self):
         self.assertEqual(self.PKG_VERSION, zstd.version())
@@ -131,3 +131,16 @@ class BaseTestZSTD(unittest.TestCase):
 
         for level in range(0, 20):
             self.assertEqual(data, zstd.decompress(zstd.compress(data, level + 1)))
+
+    def helper_compression_multiple_blocks(self):
+        # https://github.com/sergey-dryabzhinsky/python-zstd/issues/94
+        # An conctenaed blocks should be able to be decompressed
+        if sys.hexversion < 0x03000000:
+            import codecs
+            data = codecs.decode("28b52ffd200631000068656c6c6f0a28b52ffd2006310000776f726c640a", 'hex_codec')
+            odata = "hello\nworld\n"
+        else:
+            data = bytes.fromhex("28b52ffd200631000068656c6c6f0a28b52ffd2006310000776f726c640a")
+            odata = b"hello\nworld\n"
+
+        self.assertEqual(odata, zstd.decompress(data))
diff --git a/tests/test_compress.py b/tests/test_compress.py
index ad6ba9b..78bde28 100644
--- a/tests/test_compress.py
+++ b/tests/test_compress.py
@@ -39,9 +39,13 @@ class TestZstdCompress(BaseTestZSTD):
 
     def test_compression_level20(self):
         BaseTestZSTD.helper_compression_level20(self)
-    
+
     def test_compression_empty_string(self):
         BaseTestZSTD.helper_compression_empty_string(self)
 
+    def test_compression_multiple_blocks(self):
+        BaseTestZSTD.helper_compression_multiple_blocks(self)
+
+
 if __name__ == '__main__':
     unittest.main()
EOF_114329324912

python setup.py build_ext --inplace --force || fail 'Project build failed'
set +x
printf '%s\n' '>>>>> Start Test Output'
python -m unittest -v tests.test_compress.TestZstdCompress.test_compression_empty_string tests.test_compress.TestZstdCompress.test_compression_level20 tests.test_compress.TestZstdCompress.test_compression_default_level tests.test_compress.TestZstdCompress.test_compression_multiple_blocks 2>&1
test_status=$?
# SWE-bench records the status of the command immediately before the end marker.
(exit "$test_status")
printf '%s\n' '>>>>> End Test Output'
git checkout a542fd7c8de0c081c0e563940ece5510b71e3c35 -- tests/base.py tests/test_compress.py || fail 'Test file restoration failed'
exit "$test_status"
