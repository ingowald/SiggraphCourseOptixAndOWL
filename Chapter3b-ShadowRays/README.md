# Step 3b: Shadow Rays

Adds a hard-coded directional light and traces a **shadow ray** from
every visible surface point to it.

## Recipe: from step 3a to this step

1. add `isShadowRay` and the world-space `hit.position` to the PRD
2. in CH, compute world-space vertices, normal, and hit position.
   Early-out for shadow rays
3. in raygen, face-forward the normal, offset the hit point, trace a
   shadow ray toward the light, and shade
4. add an `enableShadows` launch param, toggled with space

## What's new relative to 3a

- **PRD** gains `isShadowRay` and `hit.position` (world space).
- **Closest hit**:
  - for shadow rays, only sets `hadHit` and returns early
  - otherwise transforms the triangle's vertices to world space
    (`optixTransformPointFromObjectToWorldSpace()`), computes the
    world-space normal from them, and computes the hit point by
    interpolating the world-space vertices with the barycentrics. This
    is more accurate than `org + t*dir`; the alternative is kept under
    `#if`.
- **Raygen** after a primary hit:
  - face-forwards the normal
  - offsets the shadow-ray origin along the normal by a small epsilon
    *relative to the magnitude of the hit position*, to avoid
    self-intersection
  - traces a second ray toward the light, using the same ray type and
    PRD with `isShadowRay = true`
  - shading = small ambient eye-light term + `N·L` if not shadowed
- **Interactivity**: a new `enableShadows` launch param, toggled with
  **space** (`SampleViewer::key()` override).

Using a single ray type and a flag in the PRD is the simplest way to
add shadow rays. The next step does it properly with two ray types.

## Result

![final image of this step](result.jpg)
