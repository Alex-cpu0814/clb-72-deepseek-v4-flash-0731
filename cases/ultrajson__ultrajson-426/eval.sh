#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 9c589d1cb5dc81552aa8ee72694cb830bed099c6
git checkout 9c589d1cb5dc81552aa8ee72694cb830bed099c6 -- tests/test_ujson.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/tests/test_ujson.py b/tests/test_ujson.py
index 9123254..0c2f4cd 100644
--- a/tests/test_ujson.py
+++ b/tests/test_ujson.py
@@ -249,6 +249,13 @@ def test_encode_to_utf8():
     assert dec == json.loads(enc)
 
 
+def test_encode_indent():
+    test_input = '{\n    "obj": 31337\n}'
+    obj = ujson.decode(test_input)
+    output = ujson.encode(obj, indent=4)
+    assert test_input == output
+
+
 def test_decode_from_unicode():
     test_input = '{"obj": 31337}'
     dec1 = ujson.decode(test_input)
EOF_114329324912
python setup.py build_ext -i --force || exit 2
: '>>>>> Start Test Output'
(python -m pytest -c /dev/null --rootdir=/testbed -p no:cacheprovider -vv --color=no -o console_output_style=classic \
    tests/test_ujson.py::test_encode_dict_conversion \
    tests/test_ujson.py::test_encode_list_conversion \
    tests/test_ujson.py::test_decode_from_unicode \
    tests/test_ujson.py::test_encode_indent) | cat
: '>>>>> End Test Output'
git checkout 9c589d1cb5dc81552aa8ee72694cb830bed099c6 -- tests/test_ujson.py
