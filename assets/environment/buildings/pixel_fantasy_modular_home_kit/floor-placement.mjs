import * as THREE from 'three';

// The immutable 4 m x 8 m producer texture spans two 4 m bays. Repeated
// instances need placement-dependent UVs; copying unchanged UVs resets phase.
// Call after placing the complete assembly and before merging or exporting.
// This keeps the texture aligned in world X/Z even for rotated placements.
export function applyFloorWorldPhase(root) {
 root.updateMatrixWorld(true);
 let updated=0;
 root.traverse(mesh=>{
  if(!mesh.isMesh || mesh.material?.userData?.sourceTextureSha256!=='ec71bfd5d922781081064d1a9661548aabb5c80cae55c318e411a3d81e2842e6')return;
  mesh.geometry=mesh.geometry.clone();
  const positions=mesh.geometry.getAttribute('position'),uv=new Float32Array(positions.count*2),p=new THREE.Vector3();
  for(let i=0;i<positions.count;i++){p.fromBufferAttribute(positions,i).applyMatrix4(mesh.matrixWorld);uv[2*i]=p.x/4;uv[2*i+1]=p.z/8;}
  mesh.geometry.setAttribute('uv1',new THREE.BufferAttribute(uv,2));updated++;
 });
 return updated;
}
