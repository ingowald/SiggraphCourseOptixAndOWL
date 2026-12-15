# Step 2d: Simple Shading

Adds **per-geometry program data** to the triangles geometry type, so
that the closest-hit program can look up the triangle it hit and shade
it.

## Recipe: from step 2c to this step

1. add `vertices`, `indices`, and `baseColor` to `TrianglesGeomData`
2. declare them as vars of the geom type, and set them per geom
3. in CH, look up the triangle, compute its normal, and shade

## What's new relative to 2c

- **`TrianglesGeomData`** (previously empty) gets `vec3f *vertices`,
  `vec3i *indices`, and `vec3f baseColor`. They're declared via
  `OWLVarDecl`s (`OWL_BUFPTR`, `OWL_BUFPTR`, `OWL_FLOAT3`) on the geom
  type, and set per geom with `owlGeomSetBuffer()` / `owlGeomSet3f()`.
  The same vertex and index buffers now serve two purposes: as BVH
  build input (`owlTrianglesSetVertices/Indices`) and as program data.
- **Closest hit**: reads its data with
  `owl::getProgramData<TrianglesGeomData>()`, fetches the triangle's
  vertices via `optixGetPrimitiveIndex()`, computes the geometric
  normal, and shades with a simple "eye light" term
  (`|dot(N, rayDir)|`). The color is mostly `baseColor` plus a little
  per-primitive random color, so individual triangles stay visible.

## Result

![final image of this step](result.jpg)
