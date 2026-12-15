# Step 5a: User Geometry

Renders Pete Shirley's "Ray Tracing in One Weekend" scene (hundreds of
spheres) with **user-defined geometry**: custom bounds and
intersection programs instead of built-in triangles.

## Recipe: from step 4c to this step

1. for this sample we use only one ray type; there are no light
   sources, so no shadow rays
2. change the geom type to `OWL_GEOM_USER`
3. create the group with `owl`***`User`***`GeomGroupCreate()`
4. write and set the intersection program
5. write and set the bounds program
6. use `OWL_USER_TYPE(Metal)` etc. for the material buffers
7. **do not forget** `owlGeomSetPrimCount()`

## What's new relative to 4c

This step is a fresh scene rather than an incremental change. There is
no mesh loading, no textures, and no lights or shadow rays, so it uses
only **one ray type** again.

- **Geometry type**: `owlGeomTypeCreate(owl, OWL_GEOM_USER, ...)`
  with:
  - a **bounds program** (`OPTIX_BOUNDS_PROGRAM`, set via
    `owlGeomTypeSetBoundsProg()`), which OWL runs to compute each
    primitive's box for the BVH build
  - an **intersection program** (`OPTIX_INTERSECT_PROGRAM`, set via
    `owlGeomTypeSetIntersectProg()`): ray/sphere test, then
    `optixReportIntersection()`
- **One geom per material type** (lambertian, metal, dielectric). Each
  geom holds an array of spheres (`owlGeomSetPrimCount()` must be set
  for user geoms!) plus a parallel array of materials. The material
  array is passed as an untyped `void*` together with a `materialType`
  tag, and the raygen program casts it to the right type. Struct
  buffers use `OWL_USER_TYPE(T)`.
- All three geoms go into one BLAS via `owlUserGeomGroupCreate()`.
- **Intersection-to-CH communication**: the intersection program
  writes the object-space hit position and normal directly into the
  PRD, and the CH program transforms them to world space and adds the
  material info.
- **Materials**: RTOW-style `Lambertian`, `Metal` (with fuzz), and
  `Dielectric`, declared in `deviceCode.h`. Their scatter functions
  are compiled only for the device (`#ifdef __CUDA_ARCH__`).
- **Camera**: RTOW's camera by default (press **space** to return to
  it), or one given with `--camera` / `-fovy`.

## Result

![final image of this step](result.jpg)

(512 accumulated frames.)
