// Fabriquer un comparateur hors ligne et une copie de travail Motion Studio.
// Aucun changement dans les banques de campagne ou les retouches de l'auteur.
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const Raster=require('../../../../sdk/tools/rig/raster'),Pose=require('../../../../sdk/tools/pose')
const Dwarf=require('../forge/dwarf'),Art=require('../forge/art')
const {actions,adapt}=require('./adapt'),data=require('./motions.json')
const hybrid=process.argv.includes('--hybrid')
const paint=hybrid?require('../hybrid/paint'):null
const out=path.join(__dirname,'../../out')
const atlas=JSON.parse(fs.readFileSync(path.join(out,'Animations.html'),'utf8').match(/^const data=(.*)$/m)[1])
const project=structuredClone(atlas.edits||{version:1,clips:[]}),clips=[]
const ids=['hips','shoulder','head','elbow','hand','hammer','knee','foot','backKnee','backFoot']
const bones=['hips','torso','head','shoulder','elbow','hand','hip','knee','foot','backShoulder','backElbow','backHand','backHip','backKnee','backFoot','grip','hammer']
function render(p){
  const g=new Raster(64,48)
  Art.draw(g,p)
  assert.equal(g.clipped,0)
  return g.indexed()
}
for(const [name,action] of Object.entries(actions)){
  const motion=data.clips[name],c=atlas.clips.find(v=>v.actor===Dwarf.name&&v.action===action)
  assert.equal(motion.frames.length,c.n)
  const track=Pose.empty(c),frames=[],poses=[]
  const jump=hybrid&&action==='Battle jump'?require('../hybrid/jump'):null
  const fall=hybrid&&name==='Death_A'?require('../hybrid/fall'):null
  // Maintien de 460 ms à pleine charge, puis traversée en cinq tops PAL.
  const windup=hybrid&&action==='Charged smash'?[5,4,4,5,6,23,3,2]:null
  for(let k=0;k<c.n;k++){
    const {source,p}=adapt(name,motion,k)
    let pixels=render(p)
    const sourcePose=hybrid?structuredClone(p):p
    if(name==='Death_A'){
      // Reposer le corps sur la dernière ligne utile après le vol.
      const dy=44-Math.ceil(pixels.replace(/\.+$/,'').length/64)
      if(k<2||k>=5){
        for(const id of bones)p[id].y+=dy
        pixels=render(p)
      }
    }
    const reference=pixels
    let final=p
    if(hybrid){
      const g=new Raster(64,48)
      final=paint(g,sourcePose,action,k)
      assert.equal(g.clipped,0,name+' frame '+k)
      // Aucun retour vers la cible avant la traversée. Au décollage
      // du marteau, le bassin mène et le poing monte à l'aplomb.
      if(windup&&k>0&&k<=6){
        for(const joint of ['shoulder','elbow','hand','hammer']){
          const prev=track[k-1].anchors[ids.indexOf(joint)][0]
          assert.ok(Math.round(final[joint].x)<=Math.round(prev),joint+' frame '+k)
        }
        if(k===6){
          const hand=track[5].anchors[ids.indexOf('hand')]
          assert.equal(final.hand.x,hand[0])
          assert.ok(final.hand.y<hand[1])
        }
      }
      if(windup&&k===7)assert.ok(final.shoulder.x>final.backShoulder.x)
      if(windup&&k===5){
        assert.ok(final.shoulder.x<final.backShoulder.x&&final.shoulder.y<final.backShoulder.y)
        assert.ok(final.shoulder.x-final.hand.x>=12)
        assert.ok(final.hammer.x<final.hand.x)
        assert.ok(Math.abs(final.elbow.y-final.hand.y)<=1)
      }
      pixels=g.indexed()
      assert.match(pixels,/^[.0-9ab]{3072}$/)
    }
    assert.match(pixels.slice(44*64),/^\.+$/)
    if(c.n===32){
      assert.ok(Math.max(p.knee.y,p.backKnee.y)<35.5)
      assert.ok(Object.values(p.miss).every(d=>d<1e-6))
      const step=k%16,run=action==='Run'
      const foot=k<16?p.foot:p.backFoot
      const floor=pixels.slice(43*64,44*64)
      if(step<=(run?10:16)){
        assert.equal(Math.round(foot.x),run?(k<16?41:37)-step*2:37-step)
        assert.equal(floor.slice(foot.x-3,foot.x+6),'000000000')
      }else assert.match(floor,/^\.+$/)
    }
    const original=Pose.decode(c,k),row=track[k]
    row.anchors=ids.map(id=>[final[id].x,final[id].y])
    row.ticks=jump?jump.ticks[k]:fall?fall.ticks[k]:Math.round((k+1)*motion.ms/(20*c.n))-Math.round(k*motion.ms/(20*c.n))
    if(windup&&k<windup.length)row.ticks=windup[k]
    if(windup&&k===8)assert.equal(track.slice(0,k).reduce((s,r)=>s+r.ticks,0),52)
    for(let i=0;i<original.length;i++)if(original[i]!==pixels[i])row.paint[i]=pixels[i]
    frames.push(pixels)
    const lift=action==='Battle jump'?Math.max(0,Math.round((source[8][1]-155)*.05)):0
    if(jump){
      // La fenêtre ST réserve douze lignes au-dessus de la cellule.
      const rise=jump.lift[k]
      assert.ok(pixels.search(/[^.]/)>=64*(rise-12),'jump top '+k)
      const floor=pixels.slice(43*64)
      if(!rise){
        for(const x of [20,36])assert.equal(floor[x],'0')
      }else assert.match(floor,/^\.+$/)
      assert.ok(Math.abs(Math.hypot(final.hand.x-final.hammer.x,final.hand.y-final.hammer.y)-13)<1e-6)
    }
    if(fall){
      // Les deux yeux et l'anneau de barbe doivent rester visibles,
      // sur le dessin entier avant le défilement vers le bas.
      const eyeY=final.head.y-1
      const ringY=final.head.y+16
      for(const side of [-1,1]){
        const x=32+side*6
        assert.equal(pixels[eyeY*64+x],'a')
        assert.equal(pixels[eyeY*64+x-side*2],'0')
      }
      assert.match(pixels.slice(ringY*64+28,ringY*64+37),/9[a9]/)
      assert.ok(fall.lift[k]<=12)
      if(fall.descent[k])assert.equal(fall.descent[k].length,row.ticks)
      if(k===c.n-1)assert.ok(Math.floor(pixels.search(/[^.]/)/64)+14-fall.lift[k]>=66)
    }
    poses.push(hybrid?{descent:fall?.descent[k],reference,pixels,original,lift,rise:jump?jump.lift[k]:fall?fall.lift[k]:lift,ticks:row.ticks,anchors:row.anchors}:
      {source,target:bones.map(id=>[p[id].x,p[id].y]),pixels,original,lift})
  }
  Pose.validate(c,track)
  frames.forEach((f,i)=>assert.equal(Pose.pixels(c,track,i),f))
  project.clips=project.clips.filter(v=>v.actor!==c.actor||v.action!==action)
  project.clips.push({actor:c.actor,action,w:64,h:48,track,frames})
  clips.push({name,action,ms:jump||fall||windup?track.reduce((s,r)=>s+r.ticks,0)*20:motion.ms,poses})
  console.log(name+' -> '+action+' : '+frames.length+' frames')
}
// Le lecteur ST conserve les cinq comparaisons KayKit. L'atelier HTML
// joint le catalogue du jeu, y compris les poses retouchées localement.
const skeletons=hybrid?JSON.parse(fs.readFileSync(path.join(out,'skeletons.json'),'utf8')):null
const library=hybrid?atlas.clips.map((c,index)=>{
  const {rigs,actor:owner,action:motion}=skeletons[index]
  assert.ok(owner===c.actor&&motion===c.action&&rigs.length===c.n)
  const edits=atlas.edits?.clips.find(e=>e.actor===c.actor&&e.action===c.action)
  const {actor,action,w,h,ticks,palette,engine}=c
  const frames=Array.from({length:c.n},(_,k)=>edits?.frames[k]??Pose.decode(c,k))
  return {actor,action,w,h,ticks,palette,engine,frames,rigs}
}):undefined
const doc=JSON.stringify({clips,palette:Dwarf.palette,library}).replaceAll('<','\\u003c')
const html=fs.readFileSync(path.join(__dirname,hybrid?'../hybrid/viewer.html':'viewer.html'),'utf8').replace('/*DATA*/',()=>doc)
fs.writeFileSync(path.join(out,hybrid?'Hybrid.html':'KayKit.html'),html)
fs.writeFileSync(path.join(out,hybrid?'hybrid-edits.json':'kaykit-edits.json'),JSON.stringify(project))
