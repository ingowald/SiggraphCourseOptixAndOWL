# Step 4c: Reflection and Refraction

Adds **specular** (glass/water) materials to the path tracer, and
smooth **shading normals**.

## Recipe: from step 4b to this step

1. add `ior` and a `normals` buffer to the geom data; set `ior` from
   dielectric/transmissive materials
2. interpolate shading normals in CH
3. let shadow rays pass through glass in the shadow AH
4. replace the diffuse bounce with `Lambertian`/`Dielectric` scatter
   functions, and track diffuse and specular bounces separately

## What's new relative to 4b

- **Geom data**: `float ior` and an optional `vec3f *normals` buffer
  (vertex normals).
- **Host material setup**:
  - `mini::Dielectric` sets `ior = etaInside`
  - `mini::DisneyMaterial` with `transmission > 0` uses its `ior`
  - anything else is diffuse (`ior = 1`)
- **Closest hit**: if the mesh has vertex normals, interpolates them
  and transforms them to world space as the shading normal. Passes
  `ior` on in the PRD.
- **Shadow-ray any-hit**: hits on glass (`ior != 1`) are ignored, so
  glass doesn't cast shadows in this simple model.
- **Raygen** uses "Ray Tracing in One Weekend"-style scatter
  functions:
  - `Lambertian::scatter()`: cosine-weighted diffuse bounce
  - `Dielectric::scatter()`: reflects or refracts, chosen by a
    Schlick-Fresnel coin flip; total internal reflection is handled
  - direct (shadow-ray) lighting is only computed at diffuse hits
  - the epsilon offset of the new ray's origin moves to the far side
    of the surface when the ray refracts through it
  - separate bounce limits for diffuse (`MAX_DIFFUSE_BOUNCES`) and
    specular (`MAX_SPECULAR_BOUNCES`) bounces
- **space** still toggles direct-light-only rendering. In this step
  that means stopping at the first *diffuse* hit, so specular paths
  still work.
- Default model: `data/ls.mini` (it has water). If it can't be loaded,
  the sample prints where to get it and exits.

## Result

![final image of this step](result.jpg)

(512 accumulated frames of the landscape scene. Note the water.)
