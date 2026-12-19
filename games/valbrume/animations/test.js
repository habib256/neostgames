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
  const free=['Walk','Run','Idle','Hello'].includes(c.action)
  const key=pose.delta(pose.empty(c),0)
  assert.deepEqual(pose.drag(key,4,2,0,true,c)[5],free?[0,0]:[2,0])
  for(const [k,pixels] of clip.frames.entries()){
    assert.equal(pose.decode(c,k),pixels)
    assert.deepEqual(c.anchors[k],clip.track[k].anchors)
  }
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
