#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff c09d677a6c1c2e814683576035f13c6a07d64f67
git checkout c09d677a6c1c2e814683576035f13c6a07d64f67 -- test/draw_test.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/test/draw_test.py b/test/draw_test.py
index 8ad7d0d18..b80884495 100644
--- a/test/draw_test.py
+++ b/test/draw_test.py
@@ -4950,6 +4950,34 @@ class DrawRectMixin(object):
 
             self.assertNotEqual(color_at_pt, self.color)
 
+    def test_rect__draw_line_width(self):
+        surface = pygame.Surface((100, 100))
+        color = pygame.Color(255, 255, 255)
+        rect_width = 80
+        rect_height = 50
+        line_width = 10
+        pygame.draw.rect(
+            surface, color, pygame.Rect(0, 0, rect_width, rect_height), line_width
+        )
+        for i in range(line_width):
+            self.assertEqual(surface.get_at((i, i)), color)
+            self.assertEqual(surface.get_at((rect_width - i - 1, i)), color)
+            self.assertEqual(surface.get_at((i, rect_height - i - 1)), color)
+            self.assertEqual(
+                surface.get_at((rect_width - i - 1, rect_height - i - 1)), color
+            )
+        self.assertEqual(surface.get_at((line_width, line_width)), (0, 0, 0))
+        self.assertEqual(
+            surface.get_at((rect_width - line_width - 1, line_width)), (0, 0, 0)
+        )
+        self.assertEqual(
+            surface.get_at((line_width, rect_height - line_width - 1)), (0, 0, 0)
+        )
+        self.assertEqual(
+            surface.get_at((rect_width - line_width - 1, rect_height - line_width - 1)),
+            (0, 0, 0),
+        )
+
     def test_rect__bounding_rect(self):
         """Ensures draw rect returns the correct bounding rect.
 
EOF_114329324912
python setup.py build --build-lib /testbed/build/local --build-temp /testbed/build/temp --force || exit 2
: '>>>>> Start Test Output'
(python -c 'import unittest; unittest.main(module=None, testRunner=unittest.TextTestRunner(verbosity=2, descriptions=False))' \
    test.draw_test.DrawRectTest.test_rect__fill \
    test.draw_test.DrawRectTest.test_rect__one_pixel_lines \
    test.draw_test.DrawRectTest.test_rect__args_without_width \
    test.draw_test.DrawRectTest.test_rect__draw_line_width 2>&1) | cat
: '>>>>> End Test Output'
git checkout c09d677a6c1c2e814683576035f13c6a07d64f67 -- test/draw_test.py
