#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 2d7786bc2453561a696281299104f95814e676b3
git checkout 2d7786bc2453561a696281299104f95814e676b3 -- test/surface_test.py test/test_utils/unittest.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/test/surface_test.py b/test/surface_test.py
index a0fa54d11..1224ced53 100644
--- a/test/surface_test.py
+++ b/test/surface_test.py
@@ -1527,6 +1527,42 @@ class SurfaceBlendTest (unittest.TestCase):
                                      (dst.get_at((x, y)), tst.get_at((x, y)),
                                       x, y))
 
+
+
+
+    def test_blit_blend_big_rect(self):
+        """ test that an oversized rect works ok.
+        """
+        color = (1, 2, 3, 255)
+        area = (1, 1, 30, 30)
+        s1 = pygame.Surface((4, 4), 0, 32)
+        r = s1.fill(special_flags=pygame.BLEND_ADD, color=color, rect=area)
+        self.assertEquals(pygame.Rect((1, 1, 3, 3)), r)
+        self.assert_(s1.get_at((0, 0)) == (0, 0, 0, 255))
+        self.assert_(s1.get_at((1, 1)) == color)
+
+
+        black = pygame.Color("black")
+        red = pygame.Color("red")
+        self.assertNotEqual(black, red)
+
+        surf = pygame.Surface((10, 10), 0, 32)
+        surf.fill(black)
+        subsurf = surf.subsurface(pygame.Rect(0, 1, 10, 8))
+        self.assertEqual(surf.get_at((0, 0)), black)
+        self.assertEqual(surf.get_at((0, 9)), black)
+
+        subsurf.fill(red, (0, -1, 10, 1), pygame.BLEND_RGB_ADD)
+        self.assertEqual(surf.get_at((0, 0)), black)
+        self.assertEqual(surf.get_at((0, 9)), black)
+
+        subsurf.fill(red, (0, 8, 10, 1), pygame.BLEND_RGB_ADD)
+        self.assertEqual(surf.get_at((0, 0)), black)
+        self.assertEqual(surf.get_at((0, 9)), black)
+
+
+
+
     def test_GET_PIXELVALS(self):
         # surface.h GET_PIXELVALS bug regarding whether of not
         # a surface has per-pixel alpha. Looking at the Amask
EOF_114329324912
(sed -i 's/types.UnboundMethodType/types.FunctionType/; s/stream=sys.stderr, descriptions=1/stream=sys.stderr, descriptions=0/' test/test_utils/unittest.py &&
    python setup.py build --build-lib /testbed/build/local --build-temp /testbed/build/temp --force &&
    cp lib/freesansbold.ttf /testbed/build/local/pygame/freesansbold.ttf) || exit 2
: '>>>>> Start Test Output'
(python -m test.test_utils.unittest -v \
    test.surface_test.SurfaceTypeTest.test_copy \
    test.surface_test.SurfaceTypeTest.test_get_bytesize \
    test.surface_test.SurfaceTypeTest.test_get_rect \
    test.surface_test.SurfaceBlendTest.test_blit_blend_big_rect 2>&1) | cat
: '>>>>> End Test Output'
git checkout 2d7786bc2453561a696281299104f95814e676b3 -- test/surface_test.py test/test_utils/unittest.py
