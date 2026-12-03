#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 5f1d4528b46d7f3c368db6e1c395ffb0ae83623d
git checkout 5f1d4528b46d7f3c368db6e1c395ffb0ae83623d -- test/draw_test.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/test/draw_test.py b/test/draw_test.py
index a08d3c551..e38fda05a 100644
--- a/test/draw_test.py
+++ b/test/draw_test.py
@@ -466,7 +466,6 @@ class DrawPolygonTest(unittest.TestCase):
             for y in range(10):
                 if (x in range(2, 5) and y <7) or (y in range(2, 5) and x < 7):
                     # we are on the border of the cross:
-                    # FIXME currently the test fails here for (0, 4), (1, 4), (5, 4) and (6, 4)
                     self.assertEqual(self.surface.get_at((x, y)), GREEN, msg=str((x, y)))
                 else:
                     # we are outside
@@ -510,7 +509,6 @@ class DrawPolygonTest(unittest.TestCase):
         pygame.draw.rect(self.surface, RED, (0, 0, 20, 20), 0)
         pygame.draw.polygon(self.surface, GREEN, path_data, 0)
         for x in range(4, rect.width-5 +1):
-            # FIXME known to fail
             self.assertEqual(self.surface.get_at((x, 4)), GREEN)  # upper inner
 
 
EOF_114329324912
(python setup.py build --build-lib /testbed/build/local --build-temp /testbed/build/temp --force &&
    cp src_py/freesansbold.ttf /testbed/build/local/pygame/freesansbold.ttf) || exit 2
: '>>>>> Start Test Output'
(xvfb-run -a python -c 'import unittest; unittest.main(module=None, testRunner=unittest.TextTestRunner(verbosity=2, descriptions=False))' \
    test.draw_test.DrawPolygonTest.test_draw_square \
    test.draw_test.DrawPolygonTest.test_draw_diamond \
    test.draw_test.DrawPolygonTest.test_draw_symetric_cross \
    test.draw_test.DrawPolygonTest.test_illumine_shape 2>&1) | cat
: '>>>>> End Test Output'
git checkout 5f1d4528b46d7f3c368db6e1c395ffb0ae83623d -- test/draw_test.py
