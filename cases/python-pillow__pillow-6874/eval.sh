#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff c683f048eb117c572b8b4eee47a324aca165fea1
git checkout c683f048eb117c572b8b4eee47a324aca165fea1 -- Tests/test_box_blur.py Tests/test_image_filter.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/Tests/test_image_filter.py b/Tests/test_image_filter.py
index cfe46b6..a2ef228 100644
--- a/Tests/test_image_filter.py
+++ b/Tests/test_image_filter.py
@@ -24,6 +24,7 @@ from .helper import assert_image_equal, hopper
         ImageFilter.ModeFilter,
         ImageFilter.GaussianBlur,
         ImageFilter.GaussianBlur(5),
+        ImageFilter.BoxBlur(0),
         ImageFilter.BoxBlur(5),
         ImageFilter.UnsharpMask,
         ImageFilter.UnsharpMask(10),
@@ -173,3 +174,14 @@ def test_consistency_5x5(mode):
                 Image.merge(mode, source[: len(mode)]).filter(kernel),
                 Image.merge(mode, reference[: len(mode)]),
             )
+
+
+def test_invalid_box_blur_filter():
+    with pytest.raises(ValueError):
+        ImageFilter.BoxBlur(-2)
+
+    im = hopper()
+    box_blur_filter = ImageFilter.BoxBlur(2)
+    box_blur_filter.radius = -2
+    with pytest.raises(ValueError):
+        im.filter(box_blur_filter)
EOF_114329324912
python setup.py build_ext --inplace --force || exit 2
: '>>>>> Start Test Output'
(python -m pytest -vv --color=no -o console_output_style=classic \
    Tests/test_box_blur.py::test_radius_0 \
    Tests/test_box_blur.py::test_radius_1 \
    Tests/test_image_filter.py::test_invalid_box_blur_filter) | cat
: '>>>>> End Test Output'
git checkout c683f048eb117c572b8b4eee47a324aca165fea1 -- Tests/test_box_blur.py Tests/test_image_filter.py
