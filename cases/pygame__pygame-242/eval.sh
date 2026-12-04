#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 6e5ca4a046fde6c21b0386281e25a83b3c8f9ba3
git checkout 6e5ca4a046fde6c21b0386281e25a83b3c8f9ba3 -- test/freetype_test.py test/test_utils/unittest.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/test/freetype_test.py b/test/freetype_test.py
index 9624be274..8aa5a4fd0 100644
--- a/test/freetype_test.py
+++ b/test/freetype_test.py
@@ -1257,6 +1257,66 @@ class FreeTypeFontTest(unittest.TestCase):
         s = 'M' * 100000  # Way too long for an SDL surface
         self.assertRaises(pygame.error, font.render, s, (0, 0, 0))
 
+    def test_issue_242(self):
+        """Issue #242: get_rect() uses 0 as default style"""
+
+        # Issue #242: freetype.Font.get_rect() ignores style defaults when
+        #             the style argument is not given
+        #
+        # The text boundary rectangle returned by freetype.Font.get_rect()
+        # should match the boundary of the same text rendered directly to a
+        # surface. This permits accurate text positioning. To work properly,
+        # get_rect() should calculate the text boundary to reflect text style,
+        # such as underline. Instead, it ignores the style settings for the
+        # Font object when the style argument is omitted.
+        # 
+        # When the style argument is not given, freetype.get_rect() uses
+        # unstyled text when calculating the boundary rectangle. This is
+        # because _ftfont_getrect(), in _freetype.c, set the default
+        # style to 0 rather than FT_STYLE_DEFAULT.
+        #
+        font = self._TEST_FONTS['sans']
+
+        # Try wide style on a wide character.
+        prev_style = font.wide
+        font.wide = True
+        try:
+            rect = font.get_rect('M', size=64)
+            surf, rrect = font.render(None, size=64)
+            self.assertEqual(rect, rrect)
+        finally:
+            font.wide = prev_style
+
+        # Try strong style on several wide characters.
+        prev_style = font.strong
+        font.strong = True
+        try:
+            rect = font.get_rect('Mm_', size=64)
+            surf, rrect = font.render(None, size=64)
+            self.assertEqual(rect, rrect)
+        finally:
+            font.strong = prev_style
+
+        # Try oblique style on a tall, narrow character.
+        prev_style = font.oblique
+        font.oblique = True
+        try:
+            rect = font.get_rect('|', size=64)
+            surf, rrect = font.render(None, size=64)
+            self.assertEqual(rect, rrect)
+        finally:
+            font.oblique = prev_style
+
+        # Try underline style on a glyphless character.
+        prev_style = font.underline
+        font.underline = True
+        try:
+            rect = font.get_rect('  ', size=64)
+            surf, rrect = font.render(None, size=64)
+            self.assertEqual(rect, rrect)
+        finally:
+            font.underline = prev_style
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
    test.freetype_test.FreeTypeFontTest.test_freetype_Font_style \
    test.freetype_test.FreeTypeFontTest.test_freetype_Font_render_mono \
    test.freetype_test.FreeTypeFontTest.test_issue_242 2>&1) | cat
: '>>>>> End Test Output'
git checkout 6e5ca4a046fde6c21b0386281e25a83b3c8f9ba3 -- test/freetype_test.py test/test_utils/unittest.py
