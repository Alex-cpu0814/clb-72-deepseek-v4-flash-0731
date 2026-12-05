#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff d0612030a0ba7aed533e1f9115bbf4bd1019f48e
git checkout d0612030a0ba7aed533e1f9115bbf4bd1019f48e -- Tests/test_image.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/Tests/test_image.py b/Tests/test_image.py
index 3fa071b..30d093e 100644
--- a/Tests/test_image.py
+++ b/Tests/test_image.py
@@ -524,7 +524,7 @@ class TestImage:
 
         # Arrange
         target_file = "Tests/images/linear_gradient.png"
-        for mode in ["L", "P"]:
+        for mode in ["L", "P", "I", "F"]:
 
             # Act
             im = Image.linear_gradient(mode)
@@ -550,7 +550,7 @@ class TestImage:
 
         # Arrange
         target_file = "Tests/images/radial_gradient.png"
-        for mode in ["L", "P"]:
+        for mode in ["L", "P", "I", "F"]:
 
             # Act
             im = Image.radial_gradient(mode)
EOF_114329324912
python setup.py build_ext --inplace --force || exit 2
: '>>>>> Start Test Output'
(python -m pytest --forked -vv --color=no -o console_output_style=classic \
    Tests/test_image.py::TestImage::test_linear_gradient_wrong_mode \
    Tests/test_image.py::TestImage::test_radial_gradient_wrong_mode \
    Tests/test_image.py::TestImage::test_linear_gradient \
    Tests/test_image.py::TestImage::test_radial_gradient) | cat
: '>>>>> End Test Output'
git checkout d0612030a0ba7aed533e1f9115bbf4bd1019f48e -- Tests/test_image.py
