#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 6798c87caf25cedf0cef19245e7db1656aed8602
git checkout 6798c87caf25cedf0cef19245e7db1656aed8602 -- Tests/test_image.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/Tests/test_image.py b/Tests/test_image.py
index c4e6f8a..2d661a9 100644
--- a/Tests/test_image.py
+++ b/Tests/test_image.py
@@ -149,10 +149,11 @@ class TestImage:
             assert im.mode == "RGB"
             assert im.size == (128, 128)
 
-            temp_file = str(tmp_path / "temp.jpg")
-            if os.path.exists(temp_file):
-                os.remove(temp_file)
-            im.save(Path(temp_file))
+            for ext in (".jpg", ".jp2"):
+                temp_file = str(tmp_path / ("temp." + ext))
+                if os.path.exists(temp_file):
+                    os.remove(temp_file)
+                im.save(Path(temp_file))
 
     def test_fp_name(self, tmp_path):
         temp_file = str(tmp_path / "temp.jpg")
EOF_114329324912
python setup.py build_ext --inplace --force || exit 2
: '>>>>> Start Test Output'
(python -m pytest -vv --color=no -o console_output_style=classic \
    Tests/test_image.py::TestImage::test_fp_name \
    Tests/test_image.py::TestImage::test_tempfile \
    Tests/test_image.py::TestImage::test_pathlib) | cat
: '>>>>> End Test Output'
git checkout 6798c87caf25cedf0cef19245e7db1656aed8602 -- Tests/test_image.py
