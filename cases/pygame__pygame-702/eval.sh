#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 71c90cdb76cd8b12a0969f5d6314315bd0223c28
git checkout 71c90cdb76cd8b12a0969f5d6314315bd0223c28 -- test/freetype_test.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/test/freetype_test.py b/test/freetype_test.py
index e0b8803ff..34dc48726 100644
--- a/test/freetype_test.py
+++ b/test/freetype_test.py
@@ -126,7 +126,7 @@ class FreeTypeFontTest(unittest.TestCase):
         self.assertRaises(OverflowError, ft.Font, file=None, size=-1)
 
         f = ft.Font(None, size=24)
-        self.assert_(f.height > 0)
+        self.assertTrue(f.height > 0)
         self.assertRaises(IOError, f.__init__,
                           os.path.join(FONTDIR, 'nonexistant.ttf'))
 
@@ -1423,6 +1423,26 @@ class FreeTypeFontTest(unittest.TestCase):
         self.assertRaises(pygame.error, f.render_to,
                           null_surface, (0, 0), "Crash!", size=12)
 
+    def test_issue_565(self):
+        """get_metrics supporting rotation/styles/size"""
+
+        tests = [
+            {'method': 'size', 'value': 36, 'msg': 'metrics same for size'},
+            {'method': 'rotation', 'value': 90, 'msg': 'metrics same for rotation'},
+            {'method': 'oblique', 'value': True, 'msg': 'metrics same for oblique'}
+        ]
+        text = "|"
+
+        def run_test(method, value, msg):
+            font = ft.Font(self._sans_path, size=24)
+            before = font.get_metrics(text)
+            font.__setattr__(method, value)
+            after = font.get_metrics(text)
+            self.assertNotEqual(before, after, msg)
+
+        for test in tests:
+            run_test(*test.values())
+
 
 class FreeTypeTest(unittest.TestCase):
 
EOF_114329324912
(python setup.py build --build-lib /testbed/build/local --build-temp /testbed/build/temp --force &&
    cp src_py/freesansbold.ttf /testbed/build/local/pygame/freesansbold.ttf) || exit 2
: '>>>>> Start Test Output'
(xvfb-run -a python -c 'import unittest; unittest.main(module=None, testRunner=unittest.TextTestRunner(verbosity=2, descriptions=False))' \
    test.freetype_test.FreeTypeFontTest.test_freetype_Font_size \
    test.freetype_test.FreeTypeFontTest.test_freetype_Font_scalable \
    test.freetype_test.FreeTypeFontTest.test_freetype_Font_fixed_width \
    test.freetype_test.FreeTypeFontTest.test_issue_565 2>&1) | cat
: '>>>>> End Test Output'
git checkout 71c90cdb76cd8b12a0969f5d6314315bd0223c28 -- test/freetype_test.py
