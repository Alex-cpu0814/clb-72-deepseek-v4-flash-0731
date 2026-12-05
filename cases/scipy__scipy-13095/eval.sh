#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff ff177d92b79167eb5de593c9de41d3ceb97ab189
git checkout ff177d92b79167eb5de593c9de41d3ceb97ab189 -- scipy/ndimage/tests/test_interpolation.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/scipy/ndimage/tests/test_interpolation.py b/scipy/ndimage/tests/test_interpolation.py
index 6563210..389c0ad 100644
--- a/scipy/ndimage/tests/test_interpolation.py
+++ b/scipy/ndimage/tests/test_interpolation.py
@@ -1107,19 +1107,45 @@ class TestNdimageInterpolation:
         out = ndimage.zoom(arr, zoom)
         assert_array_equal(out.shape, (4, 15, 29))
 
-    @pytest.mark.parametrize('zoom', [(1, 1), (8, 2), (8, 8)])
+    @pytest.mark.parametrize('zoom', [(1, 1), (3, 5), (8, 2), (8, 8)])
     @pytest.mark.parametrize('mode', ['nearest', 'constant', 'wrap', 'reflect',
                                       'mirror', 'grid-wrap', 'grid-mirror',
                                       'grid-constant'])
     def test_zoom_by_int_order0(self, zoom, mode):
         # order 0 zoom should be the same as replication via numpy.kron
+        # Note: This is not True for general x shapes when grid_mode is False,
+        #       but works here for all modes because the size ratio happens to
+        #       always be an integer when x.shape = (2, 2).
         x = numpy.array([[0, 1],
                          [2, 3]], dtype=float)
+        # x = numpy.arange(16, dtype=float).reshape(4, 4)
         assert_array_almost_equal(
             ndimage.zoom(x, zoom, order=0, mode=mode),
             numpy.kron(x, numpy.ones(zoom))
         )
 
+    @pytest.mark.parametrize('shape', [(2, 3), (4, 4)])
+    @pytest.mark.parametrize('zoom', [(1, 1), (3, 5), (8, 2), (8, 8)])
+    @pytest.mark.parametrize('mode', ['nearest', 'reflect', 'mirror',
+                                      'grid-wrap', 'grid-constant'])
+    def test_zoom_grid_by_int_order0(self, shape, zoom, mode):
+        # When grid_mode is True,  order 0 zoom should be the same as
+        # replication via numpy.kron. The only exceptions to this are the
+        # non-grid modes 'constant' and 'wrap'.
+        x = numpy.arange(numpy.prod(shape), dtype=float).reshape(shape)
+        assert_array_almost_equal(
+            ndimage.zoom(x, zoom, order=0, mode=mode, grid_mode=True),
+            numpy.kron(x, numpy.ones(zoom))
+        )
+
+    @pytest.mark.parametrize('mode', ['constant', 'wrap'])
+    def test_zoom_grid_mode_warnings(self, mode):
+        # Warn on use of non-grid modes when grid_mode is True
+        x = numpy.arange(9, dtype=float).reshape((3, 3))
+        with pytest.warns(UserWarning,
+                          match="It is recommended to use mode"):
+            ndimage.zoom(x, 2, mode=mode, grid_mode=True),
+
     @pytest.mark.parametrize('order', range(0, 6))
     def test_rotate01(self, order):
         data = numpy.array([[0, 0, 0, 0],
EOF_114329324912
python setup.py build_ext --inplace -j 4 || exit 2
: '>>>>> Start Test Output'
(python -m pytest -vv --color=no -o console_output_style=classic -W ignore::DeprecationWarning \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_boundaries[nearest-expected_value0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_boundaries2[grid-wrap-expected_value2]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_boundary_spline_accuracy[0-grid-constant]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_boundary_spline_accuracy[2-reflect]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_boundary_spline_accuracy[3-nearest]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_boundary_spline_accuracy[5-grid-mirror]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline01[uint8-3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline01[uint16-5]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline01[int64-2]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline01[float32-3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline02[int8-4]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline02[uint16-2]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline02[uint32-3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline02[uint64-4]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline03[int8-2]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline03[int16-3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline03[int32-4]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline03[int64-5]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline03[float64-3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline04[uint8-4]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline04[uint16-5]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline04[int64-3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline04[float32-4]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline05[int8-5]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline05[uint16-3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline05[uint32-4]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_spline05[uint64-5]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform01[0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform02[4]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform04[1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform05[float64-4]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform06[2]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform07[5]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform10[2]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform13[5]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform15[3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform17[0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform18[3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform20[1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform21[4]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform23[1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform24[5]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform_vs_padded[1-nearest]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform_vs_padded[3-grid-wrap]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_geometric_transform_vs_padded[5-grid-constant]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_map_coordinates01[float64-3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_map_coordinates02[0]' \
    scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_map_coordinates_large_data \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform02[3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform04[0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform05[float64-3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform06[0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform07[4]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform09[1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform10[4]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform12[2]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform13[5]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform15[2]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform16[5]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform18[3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform20[0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform21[3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform23[1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform24[4]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform26[1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform_shift_via_grid_wrap[0-shift1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform_shift_via_grid_wrap[2-shift0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform_shift_via_grid_wrap[3-shift4]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_affine_transform_shift_via_grid_wrap[5-shift3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift01[2]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift02[5]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift04[2]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift05[complex128-0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift06[3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift08[0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift09[3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift_grid_wrap[1-shift2]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift_grid_wrap[3-shift1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift_grid_wrap[5-shift0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift_grid_constant1[1-shift0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift_grid_constant1[2-shift4]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift_grid_constant1[4-shift3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift_reflect[2]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift_nearest_boundary[False-5]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift_vs_padded[0-nearest]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift_vs_padded[2-grid-wrap]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_shift_vs_padded[4-grid-wrap]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom1[0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_affine01[float64-1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_affine01[complex128-5]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_by_int_order0[constant-zoom1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_by_int_order0[reflect-zoom2]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_by_int_order0[grid-wrap-zoom3]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_rotate01[1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_rotate02[4]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_rotate03[complex128-1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_rotate04[5]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_rotate06[2]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_rotate07[5]' \
    scipy/ndimage/tests/test_interpolation.py::test_zoom_output_shape \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[nearest-zoom0-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[nearest-zoom0-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[nearest-zoom1-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[nearest-zoom1-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[nearest-zoom2-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[nearest-zoom2-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[nearest-zoom3-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[nearest-zoom3-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[reflect-zoom0-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[reflect-zoom0-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[reflect-zoom1-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[reflect-zoom1-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[reflect-zoom2-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[reflect-zoom2-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[reflect-zoom3-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[reflect-zoom3-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[mirror-zoom0-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[mirror-zoom0-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[mirror-zoom1-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[mirror-zoom1-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[mirror-zoom2-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[mirror-zoom2-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[mirror-zoom3-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[mirror-zoom3-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-wrap-zoom0-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-wrap-zoom0-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-wrap-zoom1-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-wrap-zoom1-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-wrap-zoom2-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-wrap-zoom2-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-wrap-zoom3-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-wrap-zoom3-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-constant-zoom0-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-constant-zoom0-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-constant-zoom1-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-constant-zoom1-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-constant-zoom2-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-constant-zoom2-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-constant-zoom3-shape0]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_by_int_order0[grid-constant-zoom3-shape1]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_mode_warnings[constant]' \
    'scipy/ndimage/tests/test_interpolation.py::TestNdimageInterpolation::test_zoom_grid_mode_warnings[wrap]') | cat
: '>>>>> End Test Output'
git checkout ff177d92b79167eb5de593c9de41d3ceb97ab189 -- scipy/ndimage/tests/test_interpolation.py
