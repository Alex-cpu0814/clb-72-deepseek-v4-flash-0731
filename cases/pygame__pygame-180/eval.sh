#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff cd173f0ebf77e2b652de1a20a5f3eccf78e8cf12
git checkout cd173f0ebf77e2b652de1a20a5f3eccf78e8cf12 -- test/surface_test.py test/test_utils/unittest.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/test/surface_test.py b/test/surface_test.py
index 19f30d83f..4bf24c907 100644
--- a/test/surface_test.py
+++ b/test/surface_test.py
@@ -165,6 +165,15 @@ class SurfaceTypeTest(unittest.TestCase):
         self.assertEqual(bound_rect.width, 31)
         self.assertEqual(bound_rect.height, 31)
 
+        # Issue #180
+        pygame.display.init()
+        try:
+            surf = pygame.Surface((4, 1), 0, 8)
+            surf.fill((255, 255, 255))
+            surf.get_bounding_rect()  # Segfault.
+        finally:
+            pygame.quit()
+
     def test_copy(self):
 
         # __doc__ (as of 2008-06-25) for pygame.surface.Surface.copy:
EOF_114329324912
(sed -i 's/types.UnboundMethodType/types.FunctionType/; s/stream=sys.stderr, descriptions=1/stream=sys.stderr, descriptions=0/' test/test_utils/unittest.py &&
    python setup.py build --build-lib /testbed/build/local --build-temp /testbed/build/temp --force &&
    cp lib/freesansbold.ttf /testbed/build/local/pygame/freesansbold.ttf) || exit 2
: '>>>>> Start Test Output'
(python -m test.test_utils.unittest -v \
    test.surface_test.SurfaceTypeTest.test_copy \
    test.surface_test.SurfaceTypeTest.test_get_bytesize \
    test.surface_test.SurfaceTypeTest.test_get_rect \
    test.surface_test.SurfaceTypeTest.test_get_bounding_rect 2>&1 | tee /tmp/pygame-180-tests.log
test_status=${PIPESTATUS[0]}
if [[ "$test_status" -eq 134 || "$test_status" -eq 139 ]] &&
    grep -Fq 'test_get_bounding_rect (test.surface_test.SurfaceTypeTest) ... ' /tmp/pygame-180-tests.log; then
    printf '\n%s\n' 'test_get_bounding_rect (test.surface_test.SurfaceTypeTest) ... ERROR'
fi
exit "$test_status"
) | cat
: '>>>>> End Test Output'
git checkout cd173f0ebf77e2b652de1a20a5f3eccf78e8cf12 -- test/surface_test.py test/test_utils/unittest.py
