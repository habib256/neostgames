// Banque de campagne indépendante de l'éditeur et de ses exports HTML.
const Raster=require('../../../../sdk/tools/rig/raster')
const Rig=require('../../../../sdk/tools/rig/engine')
const dwarf=require('../forge/dwarf')
const {actions,adapt}=require('../kaykit/adapt')
const motions=require('../kaykit/motions.json')
const paint=require('./paint')
const joints=['hips','shoulder','head','elbow','hand','hammer','knee','foot','backKnee','backFoot']
function build(){
  const clips=[]
  function add(action,n,source){
    const frames=[],track=[],rigs=[]
    for(let k=0;k<n;k++){
      const g=new Raster(64,48)
      const p=source?paint(g,source(k),action,k):require('./greeting').draw(g,k,action==='Idle')
      const pixels=g.indexed()
      if(g.clipped||/[^.]/.test(pixels.slice(44*64)))throw Error(action+' outside sprite at '+k)
      const parents={head:'hips',hammer:p.stowed||['Walk','Run','Idle','Hello','Jump'].includes(action)?'hips':'hand'}
      for(const side of ['', 'back']){
        const id=n=>side?side+n[0].toUpperCase()+n.slice(1):n
        for(const [a,b] of [['shoulder','hips'],['elbow','shoulder'],['hand','elbow'],['knee','hips'],['foot','knee']])
          parents[id(a)]=b==='hips'?b:id(b)
      }
      rigs.push(Object.fromEntries(['hips',...Object.keys(parents)].map(name=>{
        const {x,y,z}=p[name]
        return [name,{x,y,z,parent:parents[name]}]
      })))
      frames.push(pixels)
      track.push({anchors:joints.map(id=>[p[id].x,p[id].y])})
    }
    clips.push({actor:dwarf.name,action,w:64,h:48,frames,track,rigs})
  }
  const guard=dwarf.clips.Guard
  add('Guard',guard.n,k=>Rig.solve(Rig.sample(guard,k),dwarf.model))
  for(const [name,action] of Object.entries(actions)){
    const motion=motions.clips[name]
    add(action,motion.frames.length,k=>adapt(name,motion,k).p)
  }
  add('Diving hammer',8,k=>adapt('Jump_Full_Short',motions.clips.Jump_Full_Short,7+k).p)
  const rise=require('./uppercut')
  add('Uppercut',rise.n,rise.pose)
  const leap=require('./leap')
  add('Jump',leap.n,leap.pose)
  add('Idle',require('./greeting').souffle.length)
  add('Hello',require('./greeting').keys.length)
  return {version:1,clips}
}
if(require.main===module)process.stdout.write(JSON.stringify(build()))
module.exports=build
