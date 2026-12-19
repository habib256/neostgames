const fs=require('node:fs')
const render=require('../../../../sdk/tools/rig/sequence')
const {id,w,h,meta,frames}=JSON.parse(fs.readFileSync(0,'utf8'))
if(!/^[a-z][a-zA-Z0-9_]*$/.test(id))throw Error('Invalid renderer')
const draw=require('./'+id+'.js')
const clip={w,h,n:frames.length,palette:Array.from({length:16},(_,i)=>i),meta}
const result=render(clip,(g,k)=>{
  if(frames[k].length!==w*h)throw Error('Invalid sprite dimensions')
  try{return draw(g,k,frames[k],clip)}
  catch(e){throw Error(id+' frame '+k+': '+e.message,{cause:e})}
})
process.stdout.write(JSON.stringify(result))
