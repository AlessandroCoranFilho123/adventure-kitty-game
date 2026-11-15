import * as THREE from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { applyFloorWorldPhase } from './floor-placement.mjs';

// Consumer entry point: build the 8 m worker from the 13 stable module IDs,
// apply the v008 floor phase, then fit the existing shared attachments.
// Returns a needs-review assembly. It does not change any catalog or source.
export async function assembleWorker8m(baseUrl='./') {
 const base=new URL(baseUrl,globalThis.location?.href),loader=new GLTFLoader();
 const [manifest,recipes,contract]=await Promise.all(['manifest.json','reference/assembly-recipes.json','mount-contract.json'].map(p=>fetch(new URL(p,base)).then(r=>r.json())));
 const recipe=recipes.recipes.find(r=>r.id==='worker-8m'),mounts=contract.assemblies.find(r=>r.stableReviewId==='worker-8m').mounts;
 const files=new Map(manifest.files.map(f=>[f.id,f])),cache=new Map();
 async function asset(id){if(!cache.has(id))cache.set(id,loader.loadAsync(new URL(files.get(id).path,base).href));return (await cache.get(id)).scene.clone(true);}
 const root=new THREE.Group();root.name='module-worker__facade-review';root.userData={stableReviewId:'worker-8m',variantKey:'module-assembly-floorboards-v008',reviewStatus:'needs-review',sourceRecipe:'worker-8m',priorApprovalsTransferred:false};
 const host=new THREE.Group();host.name='Modules';root.add(host);
 for(const part of recipe.parts){const node=new THREE.Group();node.name=part.id;node.position.fromArray(part.position);node.rotation.y=part.rotationY;node.scale.fromArray(part.scale);node.add(await asset('pixel-fantasy-rustic-worker-house-module-'+part.module));host.add(node);}
 host.traverse(n=>{if((n.userData.group??'').startsWith('OpeningCap'))n.visible=false;});
 applyFloorWorldPhase(host);
 for(const row of mounts){const mount=new THREE.Group();mount.name=row.name;mount.position.fromArray(row.position);mount.rotation.y=row.rotationY;mount.scale.fromArray(row.scale);mount.userData={attachmentId:row.id,preserveImportedRoot:true};mount.add(await asset(row.id));root.add(mount);}
 root.updateMatrixWorld(true);return root;
}
