# Step 3a: Per-Ray Data

Introduces **per-ray data (PRD)**: the closest-hit program no longer
writes pixels. It reports what it found back to the raygen program,
which does all the shading in one place.

## Recipe: from step 2e to this step

1. define a per-ray data struct; raygen passes it to `traceRay()`, CH
   fills it via `getPRD<>()`
2. remove the miss program
3. move all shading to the end of the raygen program

## What's new relative to 2e

- **`struct PerRayData`** (in `deviceCode.cu`): `hadHit`, plus hit
  information (`normal`, `baseColor`).
- **Raygen** (renamed to `renderFrame`):
  - creates a local `PerRayData prd`, passes it to
    `owl::traceRay(world, ray, prd)`, then shades: background color if
    `!prd.hadHit`, otherwise eye-light shading from `prd.hit.*`
  - `owl::traceRay()` is templated over the PRD type. It passes a
    pointer to the struct through the OptiX payload registers.
- **Closest hit**: gets a *reference* to the caller's struct via
  `owl::getPRD<PerRayData>()` and fills it in. The template type must
  match what the raygen program passed in.
- **Miss program removed**: a ray that hits nothing simply leaves
  `prd.hadHit == false`, so no miss program is needed.
- Coloring is now per geom (`optixGetSbtGASIndex()`) instead of per
  instance.
- Default model is back to `data/owls.mini`.

## Result

![final image of this step](result.jpg)
