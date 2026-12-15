# Step 2e: Instances

Adds proper **instancing**: one BLAS per unique object, and a TLAS
with one instance (BLAS + transform) per scene instance.

## Recipe: from step 2d to this step

1. build instances: one BLAS per unique object, and a TLAS with one
   transform per instance
2. use `instID` in shading (or the mesh/geom ID)
3. handle object vs. world space: either transform the normal to world
   space, or use the *object-space* ray direction (both variants are
   in the code)

## What's new relative to 2d

- **Host**:
  - The sample collects the set of *unique* `mini::Object`s referenced
    by the scene's instances, and builds exactly one BLAS per object
    (kept in a `std::map<Object::SP, OWLGroup>`).
  - The TLAS is created with
    `owlInstanceGroupCreate(owl, N, blases, nullptr, transforms)`.
    miniScene's affine transforms happen to have the same memory
    layout as `owl4x3f`, so they can be passed in directly.
  - The "only one instance" restriction from 2c/2d is gone.
- **Device**:
  - Geometric normals are computed in object space and transformed to
    world space with `optixTransformNormalFromObjectToWorldSpace()`.
  - Surfaces are colored by **instance** (`optixGetInstanceIndex()`)
    to make the instancing visible. An `#if` switch selects
    per-geom-in-BLAS coloring (`optixGetSbtGASIndex()`) instead.
- **Default model**: `data/ls.mini`, the PBRT "landscape" scene with
  about 30k instances (see the top-level README for the download). If
  it can't be loaded, the sample prints where to get it and exits. You
  can also pass any other `.mini` file. When the landscape scene is
  detected, the sample uses a hand-picked camera.

## Result

![final image of this step](result.jpg)
