// Banc hors ligne. Les noms et formats viennent de l'atlas courant.
// Aucun export vers les banques 68000 depuis cette étape de travail.
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const Pose=require('../../../../sdk/tools/pose')
const render=require('../../../../sdk/tools/rig/sequence')
const out=path.join(__dirname,'../../out')
const data=JSON.parse(fs.readFileSync(path.join(out,'Animations.html'),'utf8').match(/^const data=(.*)$/m)[1])
const actors={
 'Iron Dwarf':['biped','salle/banques.rb','raid/generators/chute.rb'],
 Brisecroc:['biped','raid/generators/ennemis.rb','raid/generators/chute.rb'],
 Sentinel:['biped','salle/rondache.rb'],
 Pirate:['biped','raid/generators/marins.rb'],Crab:['crab','raid/generators/marins.rb'],
 Kobold:['biped','raid/generators/monstres.rb'],'Renegade dwarf':['biped','raid/generators/monstres.rb'],
 Bat:['winged','raid/generators/monstres.rb'],Salamander:['salamander','raid/generators/monstres.rb'],
 'Stone golem':['biped','raid/generators/monstres.rb'],Bombardier:['biped','raid/generators/monstres.rb'],
 'Goblin King':['parts','raid/generators/poses_roi.rb'],'Iron Kraken':['parts','raid/generators/kraken.rb'],
 'Crucible Guardian':['parts','raid/generators/gardien.rb']
}
const effects=['salle/braise.rb','salle/orbe.i','salle/marteau.i','raid/generators/monstres.rb',
  'raid/generators/gardien.rb','raid/generators/roi.rb','raid/asm/regne.i']
for(const file of [...effects,...Object.values(actors).flatMap(a=>a.slice(1))])
  assert.ok(fs.existsSync(path.resolve(out,'..',file)),file)
const live=require('./bank')().clips
const candidates=require('./candidates')
const clips=[],summary=[]
const key=c=>c.actor+' / '+c.action
const pending=new Set(Object.keys(candidates))
for(const c of data.clips){
  const {actor,action,w,h,n,ticks,palette,boxes}=c
  const [family,...sources]=actors[actor]
  const source=Array.from({length:n},(_,k)=>Pose.decode(c,k))
  const bank=live.find(x=>key(x)===key(c))
  assert.ok(c.engine&&fs.existsSync(path.join(__dirname,c.engine+'.js')),key(c))
  assert.equal(c.engine==='bank',!!bank,key(c))
  if(bank)assert.deepEqual(bank.frames,source)
  const draw=candidates[key(c)]
  const trial=draw?render(c,(g,k)=>draw(g,k,structuredClone(c))):null
  pending.delete(key(c))
  const edits=data.edits?.clips.find(e=>key(e)===key(c))
  const frames=source.map((base,k)=>edits?.frames[k]??base)
  const next=trial?.map(f=>f.pixels)??frames
  const status=draw?'Trial':'Hybrid'
  const changed=frames.filter((f,k)=>f!==next[k]).length
  const row={actor,action,family,status,w,h,n,ticks,changed,sources,
    anchors:!!c.anchors,boxes:!!boxes,edited:!!edits,bank:!!c.engine,engine:c.engine}
  summary.push(row)
  clips.push({...row,palette,frames,next:trial?next:null,boxes,points:trial?.map(f=>f.points)})
}
assert.equal(pending.size,0,'Unknown motion '+[...pending])
assert.deepEqual(new Set(clips.map(c=>c.actor)),new Set(Object.keys(actors)))
assert.equal(clips.filter(c=>c.engine==='bank').length,live.length)
const report={actors:Object.keys(actors).length,motions:clips.length,
  frames:clips.reduce((n,c)=>n+c.n,0),hybrid:summary.reduce((n,c)=>n+(c.bank?c.n:0),0),clips:summary,effects}
const page=fs.readFileSync(path.join(__dirname,'migration.html'),'utf8')
fs.writeFileSync(path.join(out,'Migration.html'),page.replace('/*CLIPS*/',()=>JSON.stringify(clips).replaceAll('<','\\u003c')))
fs.writeFileSync(path.join(out,'migration.json'),JSON.stringify(report,null,2))
console.log(report.actors+' actors, '+report.motions+' motions, '+report.hybrid+'/'+report.frames+' hybrid frames')
