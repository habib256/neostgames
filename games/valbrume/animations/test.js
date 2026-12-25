// Test de toutes les poses et de la cohérence entre pistes et pixels compilés.
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const pose=require('../../../sdk/tools/pose')
const page=fs.readFileSync(path.join(__dirname,'../out/Animations.html'),'utf8')
const data=JSON.parse(page.match(/^const data=(.*)$/m)[1])
// Comparer les dessins et les articulations de l’atlas aux banques de campagne.
const bank=JSON.parse(require('node:child_process').execFileSync(process.execPath,
  [path.join(__dirname,'hybrid/bank.js')],{encoding:'utf8'}))
for(const clip of bank.clips){
  const c=data.clips.find(x=>x.actor===clip.actor&&x.action===clip.action)
  assert.equal(c.n,clip.frames.length)
  const free=['Walk','Run','Idle','Hello','Jump'].includes(c.action)
  const key=pose.delta(pose.empty(c),0)
  assert.deepEqual(pose.drag(key,4,2,0,true,c)[5],free?[0,0]:[2,0])
  for(const [k,pixels] of clip.frames.entries()){
    assert.equal(pose.decode(c,k),pixels)
    assert.deepEqual(c.anchors[k],clip.track[k].anchors)
  }
}
// Les semelles restent plantées pendant le souffle et reviennent au sol
// au terme du saut libre. Aucune cible du squelette ne doit être tronquée.
const idle=bank.clips.find(c=>c.action==='Idle')
assert.equal(idle.frames.length,8)
assert.ok(new Set(idle.frames).size>=6)
for(const f of idle.frames)assert.equal(f.slice(38*64),idle.frames[0].slice(38*64))
const rise=require('./hybrid/uppercut')
const strike=bank.clips.find(c=>c.action==='Uppercut')
const ready=bank.clips.find(c=>c.action==='Guard').frames[0]
assert.equal(strike.frames[0],ready)
assert.equal(strike.frames.at(-1),ready)
for(let k=0;k<rise.n;k++){
  const p=rise.pose(k)
  assert.ok(Object.values(p.miss).every(d=>d<.01))
  assert.deepEqual([p.foot,p.backFoot].map(f=>[Math.round(f.x),Math.round(f.y)]),[[36,40],[20,40]])
  assert.ok(Math.abs(Math.hypot(p.hammer.x-p.hand.x,p.hammer.y-p.hand.y)-13)<.01)
  if(k>=6&&k<=12)assert.ok(p.hammer.y<rise.pose(k-1).hammer.y)
}
// Garder la portée et la hauteur du contact. Le bras continue à monter
// après les deux poses actives et le fer reste dégagé du casque.
assert.deepEqual([9,10].map(k=>{
  const {hammer}=rise.pose(k)
  return [Math.round(hammer.x),Math.round(hammer.y)]
}),[[52,16],[52,12]])
const peak=rise.pose(12)
assert.ok(rise.pose(5).hammer.y-peak.hammer.y>=33)
assert.ok(peak.shoulder.y>peak.elbow.y && peak.elbow.y>peak.hand.y)
for(const k of [12,13]){
  const {hammer,hand,head}=rise.pose(k)
  assert.ok(Math.abs(hammer.x-hand.x)<1 && hammer.y<=5.1)
  assert.ok(head.y-hammer.y>=11 && hammer.x-head.x>=15)
}
const leap=require('./hybrid/leap')
for(let k=0;k<leap.n;k++){
  const p=leap.pose(k)
  assert.ok(Object.values(p.miss).every(d=>d<.01))
  assert.ok(p.stowed)
  if(k<=3||k>=12)assert.ok([p.foot,p.backFoot].every(f=>Math.round(f.y)===40))
  if(k===7)assert.ok(p.foot.y<34&&p.backFoot.y<34)
}
for(const c of data.clips){
  const t=pose.empty(c)
  pose.validate(c,t)
  for(let k=0;k<c.n;k++){
    assert.equal(pose.points(c,t,k).length,10)
    assert.equal(pose.pixels(c,t,k),pose.decode(c,k))
  }
}
const c=data.clips.find(c=>c.action==='Charged smash')
const t=pose.empty(c)
t[4].key=pose.drag(pose.delta(t,4),0,4,0,true)
assert.deepEqual(pose.delta(t,2)[5],[2,0])
t[0].curve='Hold'
assert.deepEqual(pose.delta(t,2)[5],[0,0])
pose.move(t,4,6)
assert.equal(t[4].key,null)
assert.notEqual(pose.pixels(c,t,6),pose.decode(c,6))
t[6].paint[0]='0';t[6].paint[1]='.'
assert.equal(pose.pixels(c,t,6).slice(0,2),'0.')
t[6].ticks=0
assert.throws(()=>pose.validate(c,t))
const project=process.argv[2]?JSON.parse(fs.readFileSync(process.argv[2],'utf8')):data.edits
if(project){
  assert.equal(project.version,1)
  const seen=new Set()
  for(const item of project.clips){
    const c=data.clips.find(c=>c.actor===item.actor&&c.action===item.action)
    assert.ok(c&&!seen.has(c)&&c.w===item.w&&c.h===item.h)
    seen.add(c)
    pose.validate(c,item.track)
    assert.equal(item.frames.length,c.n)
    item.frames.forEach((f,k)=>{
      const pixels=pose.pixels(c,item.track,k)
      assert.ok(pixels===(f??pose.decode(c,k)),c.actor+' / '+c.action+' frame '+(k+1))
    })
  }
}
console.log('Verified '+data.clips.length+' motions')

// Les coordonnées et la hiérarchie sont celles du générateur de campagne.
// Une pièce mécanique peut avoir sa propre racine (ex. deux pistons).
const rigs=JSON.parse(fs.readFileSync(path.join(__dirname,'../out/skeletons.json'),'utf8'))
assert.equal(rigs.length,data.clips.length)
for(const [i,{actor,action,rigs:poses}] of rigs.entries()){
  const clip=data.clips[i]
  assert.deepEqual([actor,action,poses.length],[clip.actor,clip.action,clip.n])
  for(const rig of poses){
    assert.ok(Object.values(rig).some(p=>p.parent),actor+' / '+action)
    for(const [name,p] of Object.entries(rig)){
      assert.ok([p.x,p.y,p.z].every(Number.isFinite),actor+' / '+action+' / '+name)
      const seen=new Set([name])
      for(let id=p.parent;id;id=rig[id].parent){
        assert.ok(rig[id]&&!seen.has(id),actor+' / '+action+' / '+id)
        seen.add(id)
      }
    }
  }
}
// Déplacer le coude sans toucher au dessin ni au point d'appui.
const Skeleton=require('./hybrid/skeleton')
const bind={hip:{x:1,y:3,z:0},elbow:{x:3,y:3,z:1},hand:{x:6,y:3,z:2}}
const arm=new Skeleton(bind,{elbow:'hip',hand:'elbow'},{elbow:[1,-2,3]})
assert.deepEqual(arm.points.hand,{x:7,y:1,z:5,parent:'elbow'})
assert.deepEqual(arm.points.hip,bind.hip)
const line=[]
arm.strokes('elbow',[[-2,0,0,0,0,3],[3,0,4]],(...v)=>line.push(v))
assert.deepEqual(line[0],[1,3,3])
assert.deepEqual(line.at(-2),[4,1,3])
assert.deepEqual(line.at(-1),[7,1,4])
console.log('Verified skeletons for '+rigs.reduce((n,r)=>n+r.rigs.length,0)+' frames')
