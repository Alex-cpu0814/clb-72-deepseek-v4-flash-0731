#!/bin/bash
set -uo pipefail
ulimit -c 0

fail() {
    printf '%s\n' '>>>>> Tests Errored' "$1" >&2
    exit 2
}

cd /testbed || fail 'Cannot enter /testbed'
[[ "$(git rev-parse HEAD)" == "0170e90026faca0b510bb3657439794884c25c90" ]] || fail 'Unexpected Base commit'
git checkout 0170e90026faca0b510bb3657439794884c25c90 -- tests/test_api.py || fail 'Test file restoration failed'
git apply --whitespace=nowarn - <<'EOF_114329324912' || fail 'Test patch application failed'
diff --git a/tests/test_api.py b/tests/test_api.py
index b17b3b8..92ae35c 100644
--- a/tests/test_api.py
+++ b/tests/test_api.py
@@ -136,6 +136,22 @@ def test_surface():
         s = cairo.SVGSurface(f, w, h)
 
 
+def test_surface_destroy_before_context():
+    for kind in [cairo.PDFSurface, cairo.PSSurface]:
+        surface = kind(io.BytesIO(), 1, 1)
+        ctx = cairo.Context(surface)
+        del surface
+        ctx.paint()
+
+
+def test_surface_destroy_before_surface_pattern():
+    surface = cairo.PDFSurface(io.BytesIO(), 1, 1)
+    pattern = cairo.SurfacePattern(surface)
+    del surface
+    ctx = cairo.Context(pattern.get_surface())
+    ctx.paint()
+
+
 def test_image_surface_get_data():
     surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, 3, 3)
     ctx = cairo.Context(surface)
EOF_114329324912

python setup.py build_ext --inplace --force || fail 'Project build failed'
set +x
printf '%s\n' '>>>>> Start Test Output'
PYTHONMALLOC=debug python -m pytest --forked -vv --color=no \
    tests/test_api.py::test_surface \
    tests/test_api.py::test_image_surface_get_data \
    tests/test_api.py::test_pattern \
    tests/test_api.py::test_context \
    tests/test_api.py::test_surface_destroy_before_context \
    tests/test_api.py::test_surface_destroy_before_surface_pattern
test_status=$?
# SWE-bench records the status of the command immediately before the end marker.
(exit "$test_status")
printf '%s\n' '>>>>> End Test Output'
git checkout 0170e90026faca0b510bb3657439794884c25c90 -- tests/test_api.py || fail 'Test file restoration failed'
exit "$test_status"
