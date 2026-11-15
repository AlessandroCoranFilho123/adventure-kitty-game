# Modular Home Kit

CC0-1.0. Metres. This package contains 13 structural modules, five shared facade attachments, eight floor presets, four assembled examples and a trimmed shop host. The selected awning has oatmeal fabric and warm timber. The projecting doorway porch and archived awning colour option are excluded.

Open assemblies/shop-facade-example.glb for the shop, or assemblies/worker-facade-example.glb for the worker example. assemblies/module-worker-facade-example.glb is built from the included modules. The floor-join example demonstrates placement across separate instances. Every GLB is self-contained.

For browser assembly, provide Three.js and serve this folder over HTTP. Call assembleWorker8m(baseUrl) from assemble-worker.mjs. It uses manifest.json, reference/assembly-recipes.json and mount-contract.json. The entry point creates a new derivative; review your own changes.

Apply applyFloorWorldPhase from floor-placement.mjs after instance transforms. It sets UV1 from world X/4 and world Z/8 for the retained floor image at 32 px/m. Keep imported roots and named anchors. Door and shutter movement, opening ownership and attachment transforms are in mount-contract.json.

manifest.json lists exact member hashes. Geometry, textures and the assembly helpers retain their selected bytes. Consumer manifest and mount revision pins are generated for this release; mounting transforms and motion contracts are unchanged. Additional facade layouts, roof upgrades and porch redesign remain future work.

Download naming update: use manifest.json selections for current preset paths and
hashes. mount-contract.json assembledFile paths are current; sourceFloorCandidate
records retain their original producer paths/hashes as provenance. All model bytes,
assembly helpers, stable IDs, transforms, named nodes and material definitions are
unchanged. Original manifest, mount contract and README are retained under
history/download-names-original/.
