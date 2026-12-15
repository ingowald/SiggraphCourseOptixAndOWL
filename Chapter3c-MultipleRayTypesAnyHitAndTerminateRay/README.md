# Step 3c: Multiple Ray Types, Any-Hit Programs, and `optixTerminateRay()`

Same image as 3b, but shadow rays now use their own **ray type**, with
their own PRD and their own closest-hit and any-hit programs.

## Recipe: from step 3b to this step

1. `owlContextSetRayTypeCount(owl,2)`
2. use `owl::RayT<0,2>` / `owl::RayT<1,2>` for the two ray types
3. give each ray type its own PRD struct
4. set CH and AH programs per ray type; the shadow ray's AH marks the
   ray occluded and calls `optixTerminateRay()`

## What's new relative to 3b

- **Host**:
  - `owlContextSetRayTypeCount(owl, 2)`: ray type 0 = regular rays,
    ray type 1 = shadow rays
  - CH and AH programs are set per ray type with
    `owlGeomTypeSetClosestHit(gt, rayType, ...)` and
    `owlGeomTypeSetAnyHit(gt, rayType, ...)`
  - the `enableShadows` toggle from 3b is removed
- **Device**:
  - `typedef owl::RayT<0,2> RegularRay; typedef owl::RayT<1,2> ShadowRay;`.
    With two ray types in the SBT, every trace *must* use a ray type
    that knows there are two types. A plain `owl::Ray` (which assumes
    one ray type) would index the SBT incorrectly.
  - separate PRDs: `RegularRayPRD` (as before, minus `isShadowRay`)
    and `ShadowRayPRD { bool isOccluded; }`
  - `Triangles_AH_ShadowRays`: marks the ray as occluded and calls
    `optixTerminateRay()`, since the first occluder found is enough
  - `Triangles_CH_ShadowRays` and `Triangles_AH_RegularRays` are empty
    placeholders, there to show how they'd be set up
- Default model: `data/peteAndI.mini`.

## Result

![final image of this step](result.jpg)
