# Step 3e: Alpha Textures

Uses the color texture's **alpha channel** to make parts of surfaces
transparent (like the leaves in the landscape scene), for both primary
and shadow rays, implemented in **any-hit programs**.

## Recipe: from step 3d to this step

1. the only differences that matter are on the device: check the
   texture's alpha in the AH programs (ignore the hit on regular rays,
   do not occlude on shadow rays)
2. (host and launch-param changes in this step only add the
   interactive on/off toggles)

## What's new relative to 3d

- **`Triangles_AH_RegularRays`**: samples the texture at the hit
  point. If alpha < 0.5 it calls `optixIgnoreIntersection()`, so
  traversal continues as if that hit never happened.
- **`Triangles_AH_ShadowRays`**: if alpha > 0.5 it marks the ray as
  occluded and terminates it; otherwise it ignores the hit and the
  shadow ray continues. Both AH programs do the same texture lookup
  but react to it differently.
- **Interactive comparison** (only for illustration, guarded by
  `FOR_ILLUSTRATION_ONLY`): the new launch params `doAlphaRegularRays`
  / `doAlphaShadowRays` let you switch alpha handling off per ray
  type.
  - **space** / **`\`**: cycle forward/backward through "both",
    "none", and "primary rays only"
  - **1** / **2**: jump to two landscape viewpoints where the effect
    is most visible
- Default model: `data/ls.mini`. With any other model the sample
  prints a note (press enter to continue), since the effect only shows
  with alpha-textured geometry.

## Result

![final image of this step](result.jpg)
