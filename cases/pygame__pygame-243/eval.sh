#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff e26f569b1f3e28d935327b7dfc4cb10e722a9d09
git checkout e26f569b1f3e28d935327b7dfc4cb10e722a9d09 -- test/freetype_test.py test/test_utils/unittest.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/test/freetype_test.py b/test/freetype_test.py
index d885ed68f..2648ce66b 100644
--- a/test/freetype_test.py
+++ b/test/freetype_test.py
@@ -1311,7 +1311,7 @@ class FreeTypeFontTest(unittest.TestCase):
         prev_style = font.underline
         font.underline = True
         try:
-            rect = font.get_rect('  ', size=64)
+            rect = font.get_rect(' ', size=64)
             surf, rrect = font.render(None, size=64)
             self.assertEqual(rect, rrect)
         finally:
@@ -1340,6 +1340,18 @@ class FreeTypeFontTest(unittest.TestCase):
             font.underline_adjustment = adj
             s, r = font.render("Amazon", size=19)
 
+    def test_issue_243(self):
+        """Issue Y: trailing space ignored in boundary calculation"""
+
+        # Issue #243: For a string with trailing spaces, freetype ignores the
+        # last space in boundary calculations
+        #
+        font = self._TEST_FONTS['fixed']
+        r1 = font.get_rect(" ", size=64)
+        self.assertTrue(r1.width > 1)
+        r2 = font.get_rect("  ", size=64)
+        self.assertEqual(r2.width, 2 * r1.width)
+
     def test_garbage_collection(self):
         """Check reference counting on returned new references"""
         def ref_items(seq):
EOF_114329324912
(sed -i 's/types.UnboundMethodType/types.FunctionType/; s/stream=sys.stderr, descriptions=1/stream=sys.stderr, descriptions=0/' test/test_utils/unittest.py &&
    python setup.py build --build-lib /testbed/build/local --build-temp /testbed/build/temp --force &&
    cp lib/freesansbold.ttf /testbed/build/local/pygame/freesansbold.ttf) || exit 2
: '>>>>> Start Test Output'
(python -m test.test_utils.unittest -v \
    test.freetype_test.FreeTypeFontTest.test_freetype_Font_get_rect \
    test.freetype_test.FreeTypeFontTest.test_freetype_Font_render_mono \
    test.freetype_test.FreeTypeFontTest.test_issue_242 \
    test.freetype_test.FreeTypeFontTest.test_issue_243 2>&1) | cat
: '>>>>> End Test Output'
git checkout e26f569b1f3e28d935327b7dfc4cb10e722a9d09 -- test/freetype_test.py test/test_utils/unittest.py
