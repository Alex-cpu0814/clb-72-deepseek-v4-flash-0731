#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 9ebff889d4c68927ab1c152b6ae7c8327283b6ed
git checkout 9ebff889d4c68927ab1c152b6ae7c8327283b6ed -- tests/test_surface.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/tests/test_surface.py b/tests/test_surface.py
index d5287c2..7938e4d 100644
--- a/tests/test_surface.py
+++ b/tests/test_surface.py
@@ -69,6 +69,10 @@ def test_surface_set_device_scale():
     ret = surface.set_device_scale(5.0, 3.0)
     assert ret is None
 
+    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, 100, 100)
+    with pytest.raises(cairo.Error):
+        surface.set_device_scale(1, 0)
+
 
 @pytest.mark.skipif(not cairo.HAS_PNG_FUNCTIONS, reason="not png support")
 def test_image_surface_create_for_data_array():
EOF_114329324912
python setup.py build_ext --inplace --force || exit 2
: '>>>>> Start Test Output'
(python -m pytest --forked -vv --color=no \
    tests/test_surface.py::test_surface_get_device_scale \
    tests/test_surface.py::test_surface_get_content \
    tests/test_surface.py::test_surface_get_format \
    tests/test_surface.py::test_surface_set_device_scale) | cat
: '>>>>> End Test Output'
git checkout 9ebff889d4c68927ab1c152b6ae7c8327283b6ed -- tests/test_surface.py
