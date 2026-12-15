# Step 4a: Diffuse Path Tracing

Turns the ray tracer into a simple **path tracer**: for each pixel, a
random path with a few diffuse bounces, plus explicit shadow rays
toward the directional light at every bounce.

## Recipe: from step 3e to this step

1. add a random number generator, seeded per pixel and per frame
   (`frameID`)
2. jitter the primary ray within the pixel
3. turn raygen's shading into a path loop: direct light with a shadow
   ray, then a random diffuse bounce
4. add environment light for escaping paths, and a bounce limit

## What's new relative to 3e

- **Random numbers**: `owl::common::LCG<4>` (from
  `owl/common/math/random.h`), seeded per pixel *and* per frame. A new
  `frameID` launch param is incremented on every rendered frame.
- **Pixel jitter**: the primary ray goes through a random position
  inside the pixel instead of the pixel center.
- **Path loop in raygen**, at each hit:
  1. face-forward the normal and offset the hit point
  2. direct light: if `N·L` is non-negligible, trace a shadow ray and
     add the light contribution scaled by the current path throughput
  3. sample a new direction uniformly over the hemisphere, scale the
     throughput by `2 * albedo * cos`, and trace the bounce ray. That
     factor is the Monte Carlo estimate `brdf * cos / pdf`, with the
     Lambertian `brdf = albedo/pi` and the uniform-hemisphere
     `pdf = 1/(2 pi)`.
  4. a bounce that escapes picks up constant white environment
     radiance; paths stop after `MAX_DIFFUSE_BOUNCES`, or once their
     throughput becomes negligible
- **PRD**: `hit.baseColor` becomes `brdf.diffuse`.
- The alpha-handling toggles from 3e are removed (alpha is always
  handled). **space** now toggles `disablePathTracing`, which shows
  direct lighting only.
- Each frame is an independent 1-sample-per-pixel estimate, so the
  image is noisy. 4b fixes that by accumulating frames.
- Default model: `data/owls.mini`.

## Result

![final image of this step](result.jpg)

(This is a single frame at one sample per pixel, hence the noise.)
