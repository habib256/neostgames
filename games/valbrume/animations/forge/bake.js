// Écrire un projet de retouches à part. Aucun écrasement du jeu ou des
// autres gestes. L'importeur habituel vérifie le projet avant installation.
const fs=require('node:fs'),path=require('node:path')
const Rig=require('../../../../sdk/tools/rig/engine')
const Raster=require('../../../../sdk/tools/rig/raster')
const Pose=require('../../../../sdk/tools/pose')
const asset=require('./dwarf'),art=require('./art')
const out=path.resolve(__dirname,'../../out')
const bank=process.argv[2]==='--bank'
const doc=!bank&&process.argv[2]?JSON.parse(fs.readFileSync(process.argv[2],'utf8')):
  {version:1,actor:asset.name,clips:asset.clips}
Rig.load(doc,asset)
const atlas=bank?{}:JSON.parse(fs.readFileSync(path.join(out,'Animations.html'),'utf8').match(/^const data=(.*)$/m)[1])
const project=atlas.edits||{version:1,clips:[]}
for(const [action,c] of Object.entries(doc.clips)){
  const source=bank?{w:64,h:48,n:c.n}:atlas.clips.find(x=>x.actor===doc.actor&&x.action===action)
  if(source.n!==c.n||source.w!==64||source.h!==48)throw Error('Bank size mismatch')
  const track=Pose.empty(source),frames=[]
  for(let k=0;k<c.n;k++){
    const p=Rig.solve(Rig.sample(c,k),asset.model),g=new Raster(64,48)
    art.draw(g,p)
    if(g.clipped)throw Error(action+' frame '+(k+1)+' exceeds 64 × 48')
    const pixels=g.indexed()
    frames.push(pixels)
    const row=track[k]
    row.anchors=['hips','shoulder','head','elbow','hand','hammer','knee','foot','backKnee','backFoot'].map(id=>[p[id].x,p[id].y])
    row.ticks=Rig.duration(c,k)
    if(bank)continue
    const original=Pose.decode(source,k)
    for(let i=0;i<pixels.length;i++)if(original[i]!==pixels[i])row.paint[i]=pixels[i]
  }
  project.clips=project.clips.filter(x=>x.actor!==doc.actor||x.action!==action)
  project.clips.push({actor:doc.actor,action,w:64,h:48,track,frames})
}
if(bank)process.stdout.write(JSON.stringify(project))
else {
  fs.writeFileSync(path.join(out,'forge-edits.json'),JSON.stringify(project))
  console.log('Baked '+Object.values(doc.clips).reduce((sum,c)=>sum+c.n,0)+' poses into out/forge-edits.json')
}
