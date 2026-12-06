#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff f26f9679f1b9d7fa2d0488e1e7b1256d9391a85f
git checkout f26f9679f1b9d7fa2d0488e1e7b1256d9391a85f -- tests/test_ujson.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/tests/test_ujson.py b/tests/test_ujson.py
index b11e5d2..9d37b47 100644
--- a/tests/test_ujson.py
+++ b/tests/test_ujson.py
@@ -249,11 +249,21 @@ def test_encode_to_utf8():
     assert dec == json.loads(enc)
 
 
-def test_encode_indent():
-    test_input = '{\n    "obj": 31337\n}'
+@pytest.mark.parametrize(
+    "test_input",
+    [
+        '{\n    "obj": 31337\n}',
+        "{}",
+        "[]",
+        '{\n    "a": {}\n}',
+        "[\n    []\n]",
+    ],
+)
+def test_encode_indent(test_input):
     obj = ujson.decode(test_input)
     output = ujson.encode(obj, indent=4)
     assert test_input == output
+    assert output == json.dumps(obj, indent=4)
 
 
 def test_decode_from_unicode():
EOF_114329324912
python setup.py build_ext -i --force || exit 2
: '>>>>> Start Test Output'
(python -m pytest -c /dev/null --rootdir=/testbed -p no:cacheprovider -vv --color=no -o console_output_style=classic \
    tests/test_ujson.py::test_encode_dict_conversion \
    tests/test_ujson.py::test_encode_list_conversion \
    tests/test_ujson.py::test_decode_from_unicode \
    tests/test_ujson.py::test_encode_indent) | cat
: '>>>>> End Test Output'
git checkout f26f9679f1b9d7fa2d0488e1e7b1256d9391a85f -- tests/test_ujson.py
