// Le modèle de l'éditeur et les octets natifs doivent décrire les mêmes
// groupes, y compris au miroir et à la jonction de deux mots de présence.
const fs=require('node:fs'),assert=require('node:assert/strict')
const {execFileSync}=require('node:child_process')
const Pose=require('../tools/pose'),Sprite=require('../tools/sprite')
const tool=(...args)=>execFileSync(process.argv[2],args,{encoding:'utf8'})
const html=fs.readFileSync('atlas.html','utf8')
const [clip]=JSON.parse(html.match(/^const data=(.*)$/m)[1]).clips
const {w,h}=clip
async function check(){
  const track=Pose.empty(clip)
  track[0].paint={3:'.',4:'0'}
  const frames=track.map((_,k)=>Pose.pixels(clip,track,k))
  assert.equal(frames[0].slice(3,6),'.0f')
  const save=async(name,poses)=>{
    const blob=await Sprite.png(clip,poses)
    fs.writeFileSync(name,new Uint8Array(await blob.arrayBuffer()))
  }
  await save('frame.png',[frames[0]])
  await save('strip.png',frames)
  for(const mirror of [false,true]){
    const model=frames.map(pixels=>Sprite.analyse(pixels,w,h,mirror))
    assert.equal(model[0].visible,19)
    assert.deepEqual(model[0].bounds,[mirror?1:0,0,31,9])
    assert.deepEqual(model[1].bounds,[0,0,0,0])
    for(const format of ['masked','sparse'])for(const shifts of [8,16]){
      tool('anim','strip.png','--frame','32x9','--shifts',String(shifts),'--format',format,
           ...(mirror?['--mirror']:[]),'-o','bank')
      const bank=fs.readFileSync('bank')
      const rows=tool('phases','bank').trim().split(/\r?\n/).slice(1)
      assert.equal(rows.length,2*shifts)
      let total=24
      rows.forEach((row,i)=>{
        const k=Math.floor(i/shifts),shift=i%shifts*16/shifts
        const {empty,mixed,opaque,masks,sparse}=model[k].phases[shift]
        const bytes=format==='masked'?model[k].masked:sparse
        assert.deepEqual(row.split(',').map(Number),[k,shift,empty,mixed,opaque,bytes])
        if(format==='masked')masks.forEach((mask,j)=>assert.equal(bank.readUInt16BE(total+j*10),mask))
        total+=bytes
      })
      assert.equal(total,bank.length)
    }
  }
  console.log('Atlas: edits, mirror, masks and 8/16 shift budgets OK')
}
check().catch(err=>{console.error(err);process.exitCode=1})
