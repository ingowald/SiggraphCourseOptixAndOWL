# Step 2a: First Geometry (Tracing Our First Rays)

The first sample that traces rays. It builds a hard-coded triangle
mesh (a box), puts it into a bottom-level and a top-level acceleration
structure, and traces one ray per pixel through a hard-coded camera.
The result is saved as `Chapter2a_FirstGeometry.jpg`.

## Recipe: from step 1e to this step

1. add an `OWL_GROUP` `world` to the launch params
2. create a miss program, and a triangles geometry type with a
   closest-hit program
3. build programs and pipeline *after* all types and programs exist
4. create the geometry: vertex and index buffers,
   `owlTrianglesSetVertices/Indices()`
5. build the BLAS (`owlTrianglesGeomGroupCreate`) and the TLAS
   (`owlInstanceGroupCreate`), then set `world`
6. in raygen, generate a camera ray and call `owl::traceRay()`. CH and
   miss write the pixels

## What's new relative to 1e

- **Geometry type**:
  `owlGeomTypeCreate(owl, OWL_GEOM_TRIANGLES, sizeof(TrianglesGeomData), ...)`,
  with no geometry data yet, plus a closest-hit program attached via
  `owlGeomTypeSetClosestHit(gt, 0, mod, "TrianglesCH")`.
- **Miss program**: `owlMissProgCreate()`. It writes the (white)
  background color for rays that hit nothing.
- **Geometry and accels**:
  - `owlGeomCreate()`, then vertex and index buffers set via
    `owlTrianglesSetVertices()` / `owlTrianglesSetIndices()`
  - `owlTrianglesGeomGroupCreate()` + `owlGroupBuildAccel()` builds
    the **BLAS**
  - `owlInstanceGroupCreate()` + `owlGroupBuildAccel()` builds the
    **TLAS**
  - Order matters: types and programs come first, then
    `owlBuildPrograms()`/`owlBuildPipeline()`, then geometries and
    groups, then `owlBuildSBT()`.
- **Launch params** get a new `OptixTraversableHandle world` (declared
  as `OWL_GROUP`), set to the TLAS.
- **Device code**:
  - The raygen program computes a primary ray from a hard-coded 4:3
    camera and calls `owl::traceRay(world, ray, prd)`. The PRD is a
    dummy `int` for now; step 3a introduces it properly.
  - The closest-hit program colors the pixel by the hit's barycentric
    coordinates (`optixGetTriangleBarycentrics()`). The miss program
    writes the background color. In this sample the *hit/miss
    programs* write the pixel, not the raygen program.
- The image is now 1600x1200 to match the camera's aspect ratio, and
  is flipped vertically on write (`stbi_flip_vertically_on_write`) so
  that y points up.

## Result

![final image of this step](result.jpg)
