#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff cd6b840aeab1515343a71a997b0a2ce48fce6d82
git checkout cd6b840aeab1515343a71a997b0a2ce48fce6d82 -- tests/test_surface.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/tests/test_surface.py b/tests/test_surface.py
index 8aec540..00253c5 100644
--- a/tests/test_surface.py
+++ b/tests/test_surface.py
@@ -2,6 +2,7 @@
 
 import io
 import os
+import sys
 import array
 import tempfile
 import struct
@@ -10,6 +11,15 @@ import cairo
 import pytest
 
 
+def test_image_surface_get_data_refcount():
+    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, 10, 10)
+    assert sys.getrefcount(surface) == 2
+    d = surface.get_data()
+    assert sys.getrefcount(surface) == 3
+    del d
+    assert sys.getrefcount(surface) == 2
+
+
 def test_surface_get_content():
     surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, 10, 10)
     assert surface.get_content() == cairo.Content.COLOR_ALPHA
EOF_114329324912
python setup.py build_ext --inplace --force || exit 2
: '>>>>> Start Test Output'
(python -m pytest -vv --color=no \
    tests/test_surface.py::test_surface_get_content \
    tests/test_surface.py::test_surface_get_format \
    tests/test_surface.py::test_image_surface_png_obj_roundtrip \
    tests/test_surface.py::test_image_surface_get_data_refcount) | cat
: '>>>>> End Test Output'
git checkout cd6b840aeab1515343a71a997b0a2ce48fce6d82 -- tests/test_surface.py
