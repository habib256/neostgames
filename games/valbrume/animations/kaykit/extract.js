// Ne conserver ni maillage, ni texture, ni vêtement. Positions mondiales
// en millièmes d'unité glTF, avant projection et adaptation au nain.
const fs=require('node:fs'),path=require('node:path')
const glb=require('../../../../sdk/tools/rig/glb')
const bytes=fs.readFileSync(process.argv[2])
const sha=require('node:crypto').createHash('sha256').update(bytes).digest('hex')
const g=glb(bytes)
const joints=['hips','chest','head',...['r','l'].flatMap(s=>
  ['upperarm','lowerarm','hand','upperleg','lowerleg','foot','toes'].map(j=>j+'.'+s))]
joints.push('2H_Axe','tip')
const clips={}
for(const [name,n] of Object.entries({Walking_A:32,Running_B:32,Jump_Full_Short:16,'2H_Melee_Attack_Chop':16,Death_A:10})){
  const c=g.clip(name),cycle=n===32
  const frames=Array.from({length:n},(_,i)=>{
    const point=c.sample(c.duration*i/(cycle?n:n-1))
    return joints.map(id=>(id==='tip'?point('2H_Axe',[0,1,0]):point(id)).map(v=>Math.round(v*1000)))
  })
  clips[name]={ms:Math.round(c.duration*1000),frames}
}
fs.writeFileSync(path.join(__dirname,'motions.json'),JSON.stringify({sha,joints,clips})+'\n')
