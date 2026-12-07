#!/bin/bash
set -uo pipefail
ulimit -c 0

fail() {
    printf '%s\n' '>>>>> Tests Errored' "$1" >&2
    exit 2
}

cd /testbed || fail 'Cannot enter /testbed'
[[ "$(git rev-parse HEAD)" == "5af438e6ad8e91615aac05c0ad5affc6d7161b2f" ]] || fail 'Unexpected Base commit'
git checkout 5af438e6ad8e91615aac05c0ad5affc6d7161b2f -- tests/base.py tests/test_compress.py || fail 'Test file restoration failed'
git apply --whitespace=nowarn - <<'EOF_114329324912' || fail 'Test patch application failed'
diff --git a/tests/base.py b/tests/base.py
index 74a97d5..e4b411b 100644
--- a/tests/base.py
+++ b/tests/base.py
@@ -21,6 +21,23 @@ logging.basicConfig(level=logging.INFO)
 log = logging.getLogger('ZSTD')
 log.info("Python version: %s" % sys.version)
 
+# Classic lorem ipsum
+# + За словесными горами
+bDATA = 'Lorem ipsum dolor sit amet, consectetuer adipiscing elit, sed diam nonummy nibh euismod tincidunt ut laoreet dolore magna aliquam erat volutpat.'+\
+    ' Ut wisi enim ad minim veniam, quis nostrud exerci tation ullamcorper suscipit lobortis nisl ut aliquip ex ea commodo consequat.'+\
+    ' Duis autem vel eum iriure dolor in hendrerit in vulputate velit esse molestie consequat, vel illum dolore eu feugiat nulla facilisis at vero eros et accumsan'+\
+    ' et iusto odio dignissim qui blandit praesent luptatum zzril delenit augue duis dolore te feugait nulla facilisi.'
+uDATA =\
+    ' И немного юникода.'+\
+    ' Далеко-далеко за словесными горами в стране гласных и согласных живут рыбные тексты.'+\
+    ' Вдали от всех живут они в буквенных домах на берегу Семантика большого языкового океана.'+\
+    ' Маленький ручеек Даль журчит по всей стране и обеспечивает ее всеми необходимыми правилами.'+\
+    ' Эта парадигматическая страна, в которой жаренные члены предложения залетают прямо в рот.'+\
+    ' Даже всемогущая пунктуация не имеет власти над рыбными текстами, ведущими безорфографичный образ жизни.'
+tDATA = bDATA + uDATA
+if sys.hexversion >= 0x03000000:
+    tDATA = tDATA.encode()
+
 class BaseTestZSTD(unittest.TestCase):
 
     LEGACY = False
@@ -43,21 +60,30 @@ class BaseTestZSTD(unittest.TestCase):
         self.assertEqual(DATA, zstd.loads(zstd.dumps(DATA)))
 
     def helper_compression_default_level(self):
-        if sys.hexversion < 0x03000000:
-            DATA = 'This is must be very very long string to be compressed by zstd. AAAAAAAAAAARGGHHH!!! Just hope its enough length. И немного юникода.'
-        else:
-            DATA = b'This is must be very very long string to be compressed by zstd. AAAAAAAAAAARGGHHH!!! Just hope its enough length.' + ' И немного юникода.'.encode()
-        self.assertEqual(DATA, zstd.decompress(zstd.compress(DATA)))
+        CDATA = zstd.compress(tDATA)
+        self.assertEqual(tDATA, zstd.decompress(CDATA))
+
+    def helper_compression_default_level_zero(self):
+        CDATA = zstd.compress(tDATA)
+        self.assertEqual(CDATA, zstd.compress(tDATA, 0))
+
+    def helper_compression_default_level_default(self):
+        CDATA = zstd.compress(tDATA)
+        self.assertEqual(CDATA, zstd.compress(tDATA, 3))
 
     def helper_compression_negative_level(self):
         if zstd.ZSTD_version_number() < 10304:
             return raise_skip("PyZstd was build with old version of ZSTD library (%s) without support of negative compression levels." % zstd.ZSTD_version())
 
-        if sys.hexversion < 0x03000000:
-            DATA = 'This is must be very very long string to be compressed by zstd. AAAAAAAAAAARGGHHH!!! Just hope its enough length. И немного юникода.'
-        else:
-            DATA = b'This is must be very very long string to be compressed by zstd. AAAAAAAAAAARGGHHH!!! Just hope its enough length.' + ' И немного юникода.'.encode()
-        self.assertEqual(DATA, zstd.decompress(zstd.compress(DATA, -1)))
+        CDATA = zstd.compress(tDATA, -1)
+        self.assertEqual(tDATA, zstd.decompress(CDATA))
+
+    def helper_compression_negative_level_notdefault(self):
+        if zstd.ZSTD_version_number() < 10304:
+            return raise_skip("PyZstd was build with old version of ZSTD library (%s) without support of negative compression levels." % zstd.ZSTD_version())
+
+        CDATA = zstd.compress(tDATA, -1)
+        self.assertNotEqual(CDATA, zstd.compress(tDATA, 0))
 
     def helper_compression_old_default_level(self):
         if sys.hexversion < 0x03000000:
diff --git a/tests/test_compress.py b/tests/test_compress.py
index f58123e..096deb4 100644
--- a/tests/test_compress.py
+++ b/tests/test_compress.py
@@ -18,9 +18,18 @@ class TestZSTD(BaseTestZSTD):
     def test_compression_default_level(self):
         BaseTestZSTD.helper_compression_default_level(self)
 
+    def test_compression_default_level_zero(self):
+        BaseTestZSTD.helper_compression_default_level_zero(self)
+
+    def test_compression_default_level_default(self):
+        BaseTestZSTD.helper_compression_default_level_default(self)
+
     def test_compression_negative_level(self):
         BaseTestZSTD.helper_compression_negative_level(self)
 
+    def test_compression_negative_level_notdefault(self):
+        BaseTestZSTD.helper_compression_negative_level_notdefault(self)
+
     def test_compression_old_default_level(self):
         if not self.PYZSTD_LEGACY:
             return raise_skip("PyZstd was build without legacy functions support")
EOF_114329324912

python setup.py build_ext --inplace --force || fail 'Project build failed'
set +x
printf '%s\n' '>>>>> Start Test Output'
python -m unittest -v tests.test_compress.TestZSTD.test_compression_default_level tests.test_compress.TestZSTD.test_compression_default_level_zero tests.test_compress.TestZSTD.test_compression_default_level_default tests.test_compress.TestZSTD.test_compression_negative_level tests.test_compress.TestZSTD.test_compression_negative_level_notdefault 2>&1
test_status=$?
# SWE-bench records the status of the command immediately before the end marker.
(exit "$test_status")
printf '%s\n' '>>>>> End Test Output'
git checkout 5af438e6ad8e91615aac05c0ad5affc6d7161b2f -- tests/base.py tests/test_compress.py || fail 'Test file restoration failed'
exit "$test_status"
