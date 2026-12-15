# Step 1c: Program Data

Attaches **program data** (stored in the SBT) to the raygen program,
sets it from the host, and prints it from the device.

## Recipe: from step 1b to this step

1. use the `owl::common` namespace (for `vec3f` etc)
2. add a header file that's included by both host and device code.
   `owl/owl.h` can be included in both
3. add the `RayGenData` struct
4. describe its members with `OWLVarDecl`s
5. set the values with `owlRayGenSet*()` *before* building the SBT

## What's new relative to 1b

- **Shared header** (`deviceCode.h`, new): included by both the host
  and the device code. `owl/owl.h` can be included on both sides; it
  picks the right content automatically. The header defines
  `struct RayGenData`, which exercises the different kinds of variable
  types: an `int`, a `vec3f`, a raw user-type blob, a raw pointer, and
  placeholders for a buffer pointer, a texture, and an accel handle.
  It also brings in `owl::common` (`vec3f` etc).
- **Variable declarations**: an array of `OWLVarDecl`s describes each
  member of `RayGenData` to OWL by name, type, and `OWL_OFFSETOF`
  offset. It ends with a `{ nullptr }` sentinel. Types used:
  `OWL_INT`, `OWL_FLOAT3`, `OWL_USER_TYPE(T)`, `OWL_RAW_POINTER`,
  `OWL_BUFPTR`, `OWL_TEXTURE`, `OWL_GROUP`.
- `owlRayGenCreate()` now gets `sizeof(RayGenData)` and the var decls
  (`-1` means "count up to the sentinel").
- **Setting values**: `owlRayGenSet1i`, `owlRayGenSet3f`,
  `owlRayGenSetPointer`, `owlRayGenSetRaw`, and
  `owlRayGenSetBuffer/Texture/Group` (here with null handles). All of
  these have to be called **before** `owlBuildSBT()`, which is what
  actually writes the values into the SBT.
- **Device side**: `owl::getProgramData<RayGenData>()`, which is
  syntactic sugar for casting `optixGetSbtDataPointer()`.

## Result

No image; the sample's console output looks like this:

```
********************************************
RayGen Program Data Test (printed on device)
********************************************
Data passed to us:
 - someInteger 1234567
 - somePointOrVector 1.200000 3.400000 5.670000
 - aRawUnformattedRegion: s1234567s
   (note _we_ knew that that data passed by the app
    was actually a string, even through OWL didn't)
 - someDummyPointerToABuffer: (nil)
   (this is a null pointer because we haven't even introduced
    buffers yet; this is OK, we'll do this later on)
 - someRawPointer: 0x1234567
   (this should be 0x1234567, since that's what the host is
    supposed to set in this example. As a 'RAW_POINTER' type
    OWL will simply fill in whatever the app asked it to use,
    without any translation or checking whatsoever)
Launch completed. Sample done; cleaning up:
- releasing raygen...
- releasing module...
- destroying OWL context...
All good! - Sample concluded successfully...
```
