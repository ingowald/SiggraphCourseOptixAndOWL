# Step 3d: Textures

Uses the scene's actual **materials**: per-mesh base color and color
textures.

## Recipe: from step 3c to this step

1. create a texture loader: get the mini material, read its
   `colorTexture`, and create an OWL texture from it (or `{}` if none
   is set)
2. add a `cudaTextureObject_t` to the device-side `TrianglesGeomData`
3. declare an `OWL_TEXTURE` var for it
4. `owlGeomSetTexture()` the loaded texture
5. use it in the CH (and later AH) program
6. also add a texcoords buffer, and interpolate texcoords for sampling

## What's new relative to 3c

- **`TrianglesGeomData`** gains `cudaTextureObject_t colorTexture`
  (declared as `OWL_TEXTURE`) and `vec2f *texcoords` (`OWL_BUFPTR`).
- **Host**:
  - `loadTexture()` converts a `mini::Texture` into an `OWLTexture`
    with `owlTexture2DCreate()` (RGBA8, RGBA32F, or R32F texels;
    bilinear filtering; mirror addressing). A `textureLibrary` map
    makes sure each texture is created only once, even when many
    meshes share it.
  - For each mesh: uploads the texcoords (if any), reads the
    `mini::DisneyMaterial`'s `baseColor`, and sets the texture with
    `owlGeomSetTexture()`. A null `OWLTexture` is valid and shows up
    on the device as texture object `0`. Meshes with other (or no)
    material types fall back to gray.
- **Device**: if the geom has a texture, the closest-hit program
  interpolates the texcoords and samples it with plain CUDA
  `tex2D<float4>()`. Alpha is ignored for now; 3e handles it.
- New command-line camera presets `-v0` / `-v1` (meant for the
  landscape model).

## Result

![final image of this step](result.jpg)
