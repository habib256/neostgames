// Le projet mémorise uniquement les gestes retouchés. Le canevas de la planche
// contient le résultat, sans repères de travail ni rectangles de collision.
let ink='a',gesture=null,dirty=false,dragKey=null
const editing=()=>!$('studio').hidden
const comparing=()=>editing()&&pressed('compare')
const duration=k=>clip.track[k].ticks
const notify=text=>$('notice').textContent=text
function showMask(value){
  if(value)pause(true)
  mark($('mask'),value)
  $('inspector').hidden=!value
  $('stage').parentElement.classList.toggle('inspecting',value)
}
function inspectMask(){
  const {w,h}=clip,mirror=pressed('mirror')
  const {cols,phases,masked,visible,bounds}=Sprite.analyse(Pose.pixels(clip,clip.track,frame),w,h,mirror)
  const slider=$('shift'),n=+$('shifts').value,step=16/n
  const dx=Math.floor(+slider.value/step)*step
  slider.step=step;slider.max=16-step;slider.value=dx
  $('offset').value=pad(dx)
  const phase=phases[dx]
  for(const key of ['empty','mixed','opaque'])$(key).textContent=phase[key]+' '+key
  const [x,y,bw,bh]=bounds
  $('extent').textContent=visible?visible+' px · '+bw+'×'+bh+' at '+x+','+y:'Empty frame'
  const sparse=phases.reduce((bytes,p,i)=>i%step?bytes:bytes+p.sparse,0)
  $('memory').textContent='Frame · Masked '+masked*n+' B · Sparse '+sparse+' B'+(sparse>65536?' (over 64 KiB)':'')

  // Les trois aperçus partagent l'origine décalée, sans guides de l'éditeur.
  const [colour,keep,groups]=['checker','keep','groups'].map(id=>{
    const canvas=$(id)
    canvas.width=w+16;canvas.height=h
    return canvas.getContext('2d')
  })
  if(mirror){colour.translate(w+dx,0);colour.scale(-1,1)}
  draw(colour,clip,frame,mirror?0:dx,0,w,h)
  keep.fillStyle='white';keep.fillRect(0,0,w+16,h)
  keep.fillStyle='black'
  phase.masks.forEach((mask,j)=>{
    const x=j%cols*16,y=Math.floor(j/cols)
    groups.fillStyle=mask===65535?'#373b45':mask?'#ffbf69':'#83d6be'
    groups.fillRect(x,y,16,1)
    for(let b=0;b<16;b++)if(!(mask&(0x8000>>b)))keep.fillRect(x+b,y,1,1)
  })
  groups.fillStyle='#0002'
  for(let col=1;col<cols;col++)groups.fillRect(16*col,0,1,h)
}
async function downloadPng(c,k){
  try{
    const single=k!==undefined,a=document.createElement('a')
    a.download=c.actor+' - '+c.action+(single?' '+pad(k+1):'')+'.png'
    if(!single&&!c.sheet)a.href=c.src
    else{
      const pixels=i=>Pose.pixels(c,c.track,i)
      const png=await Sprite.png(c,single?[pixels(k)]:c.track.map((_,i)=>pixels(i)))
      a.href=URL.createObjectURL(png)
      setTimeout(()=>URL.revokeObjectURL(a.href),30000)
    }
    a.click()
  }catch(e){notify('PNG export failed: '+e.message)}
}
function raster(c,k){
  if(!c.sheet){
    c.sheet=document.createElement('canvas')
    c.sheet.width=c.w*c.n;c.sheet.height=c.h
    c.sheet.getContext('2d').drawImage(c.img,0,0)
  }
  const ctx=c.sheet.getContext('2d'),image=ctx.createImageData(c.w,c.h)
  const pixels=Pose.pixels(c,c.track,k)
  for(let i=0;i<pixels.length;i++){
    if(pixels[i]!=='.')image.data.set(c.colors[parseInt(pixels[i],16)],4*i)
  }
  ctx.putImageData(image,k*c.w,0)
}
function refresh(c,only=null){
  for(let i=0;i<c.n;i++){
    if(only!==null&&i!==only)continue
    raster(c,i)
    if(c===clip){
      const ctx=$('strip').children[i].firstChild.getContext('2d')
      ctx.clearRect(0,0,c.w,c.h);draw(ctx,c,i,0,0,c.w,c.h)
    }
  }
}
function checkpoint(){
  pause(true)
  clip.undo.push(JSON.stringify(clip.track))
  if(clip.undo.length>60)clip.undo.shift()
  clip.redo=[]
}
function changed(){
  dirty=true;notify('Unsaved edits')
  refresh(clip);render()
}
function restore(from,to){
  if(!clip[from].length)return
  pause(true)
  clip[to].push(JSON.stringify(clip.track))
  clip.track=JSON.parse(clip[from].pop())
  changed()
}
function project(){
  const clips=[]
  for(const c of data.clips){
    if(JSON.stringify(c.track)===JSON.stringify(Pose.empty(c)))continue
    const frames=c.track.map((r,k)=>{
      const result=Pose.pixels(c,c.track,k)
      if(c.bank&&!/[a-f0-9]/.test(result))throw Error('Empty frame in '+c.action)
      return result===Pose.decode(c,k)?null:result
    })
    clips.push({actor:c.actor,action:c.action,w:c.w,h:c.h,track:c.track,frames})
  }
  return {version:1,clips}
}
function loadProject(doc){
  if(doc.version!==1||!Array.isArray(doc.clips))throw Error('Invalid project')
  const tracks=new Map()
  for(const item of doc.clips){
    const c=data.clips.find(x=>x.actor===item.actor&&x.action===item.action)
    if(!c||tracks.has(c)||c.w!==item.w||c.h!==item.h)throw Error('Incompatible motion')
    Pose.validate(c,item.track)
    tracks.set(c,item.track)
  }
  for(const c of data.clips){
    c.undo=[];c.redo=[];c.sheet=null;c.track=tracks.get(c)||Pose.empty(c)
    if(tracks.has(c))refresh(c)
  }
  dirty=false;notify(tracks.size+(tracks.size===1?' motion loaded':' motions loaded'))
  if(clip)select(tracks.keys().next().value||clip)
}
function setupMotion(){
  if(parseInt(ink,16)>=clip.palette.length)ink='0'
  $('palette').replaceChildren()
  clip.palette.forEach((color,i)=>{
    const b=button('palette','',()=>{ink=i.toString(16);$('tool').value='paint';render()})
    b.style.background=color;b.title='Ink '+i+' · '+color;b.setAttribute('aria-label',b.title)
  })
  Array.from($('strip').children).forEach((b,k)=>{
    b.ondragstart=e=>{dragKey=k;e.dataTransfer.setData('text/plain',String(k))}
    b.ondragover=e=>{if(dragKey!==null){e.preventDefault();b.classList.add('target')}}
    b.ondragleave=()=>b.classList.remove('target')
    b.ondragend=()=>{dragKey=null;document.querySelectorAll('.target').forEach(t=>t.classList.remove('target'))}
    b.ondrop=e=>{
      e.preventDefault();b.classList.remove('target')
      if(dragKey===null||dragKey===k)return
      checkpoint();Pose.move(clip.track,dragKey,k);frame=k;changed()
    }
  })
}
function overlay(ctx,s){
  rate()
  if(!editing())return
  const c=clip,t=c.track,r=t[frame],tool=$('tool').value,j=+$('joint').value
  $('undo').disabled=!c.undo.length;$('redo').disabled=!c.redo.length
  $('curve').value=r.curve
  if(document.activeElement!==$('ticks'))$('ticks').value=r.ticks
  mark($('key'),!!r.key)
  $('key').textContent=r.key?'◇ Remove key':'◆ Add key'
  $('bank').textContent=c.bank?'Game pixels':'Studio only'
  $('editorHelp').textContent=tool==='pose'?(c.anchors?'Drag a joint':'Guide rig · set anchors first'):
    tool==='anchor'?'Move pivots without moving pixels':'Drag to draw · right click to erase'
  $('ink').textContent='Ink '+parseInt(ink,16)+' · '+c.palette[parseInt(ink,16)]
  Array.from($('palette').children).forEach((b,i)=>mark(b,i===parseInt(ink,16)))
  Array.from($('strip').children).forEach((b,i)=>{
    b.draggable=!!t[i].key;b.classList.toggle('key',b.draggable)
    b.title=b.draggable?'Drag key to another pose':'Select pose'
    b.lastChild.nodeValue=pad(i+1)+' · '+t[i].ticks+'t'
  })
  if(comparing()){
    const a=$('original')
    a.width=c.w*s;a.height=c.h*s
    const ref=a.getContext('2d');ref.imageSmoothingEnabled=false
    if(pressed('mirror')){ref.translate(a.width,0);ref.scale(-1,1)}
    ref.drawImage(c.img,frame*c.w,0,c.w,c.h,0,0,a.width,a.height)
  }
  const xy=([x,y])=>[(x+.5)*s,(y+.5)*s]
  const p=Pose.points(c,t,frame).map(xy)
  ctx.lineWidth=1.5
  if(pressed('path')){
    ctx.strokeStyle='#ffae48';ctx.beginPath()
    t.forEach((_,k)=>ctx.lineTo(...xy(Pose.points(c,t,k)[j])))
    ctx.stroke()
    t.forEach((_,k)=>{
      const [x,y]=xy(Pose.points(c,t,k)[j])
      ctx.fillStyle=k===frame?'#fff':'#ffae48';ctx.fillRect(x-2,y-2,4,4)
    })
  }
  if(tool==='paint'||tool==='erase'||playing)return
  ctx.strokeStyle='#99ffe5';ctx.beginPath()
  Pose.parents(clip).forEach((a,i)=>{if(a>=0){ctx.moveTo(...p[a]);ctx.lineTo(...p[i])}})
  ctx.stroke()
  p.forEach(([x,y],i)=>{
    ctx.beginPath();ctx.arc(x,y,i===j?6:4,0,2*Math.PI)
    ctx.fillStyle=i===j?'#ffbf69':'#baffea';ctx.fill()
    ctx.strokeStyle='#172232';ctx.stroke()
  })
}
function cursor(e){
  const r=$('sprite').getBoundingClientRect()
  let x=Math.max(0,Math.min(clip.w-1,Math.floor((e.clientX-r.left)*clip.w/r.width)))
  if(pressed('mirror'))x=clip.w-1-x
  return [x,Math.max(0,Math.min(clip.h-1,Math.floor((e.clientY-r.top)*clip.h/r.height)))]
}
function stroke(e){
  if(!gesture||gesture.id!==e.pointerId)return
  const g=gesture,[x,y]=cursor(e),dx=x-g.x,dy=y-g.y,r=clip.track[frame]
  if(g.tool==='pose'){
    r.key=Pose.drag(g.key,g.i,dx,dy,pressed('chain'),clip)
  }else if(g.tool==='anchor'){
    r.anchors=g.anchors.map((p,i)=>i===g.i?[p[0]+dx,p[1]+dy]:p)
  }else{
    const n=Math.max(Math.abs(dx),Math.abs(dy),1)
    for(let i=0;i<=n;i++){
      const index=Math.round(g.y+dy*i/n)*clip.w+Math.round(g.x+dx*i/n)
      r.paint[index]=g.tool==='erase'?'.':ink
    }
    g.x=x;g.y=y
  }
  refresh(clip,frame);render()
}
function initStudio(){
  for(const c of data.clips){
    c.colors=c.palette.map(color=>[...color.slice(1).match(/../g).map(v=>parseInt(v,16)),255])
    c.track=Pose.empty(c);c.undo=[];c.redo=[]
  }
  if(data.edits){try{loadProject(data.edits)}catch(e){notify(e.message)}}
  Pose.labels.forEach((label,i)=>$('joint').add(new Option(label,i)))
  Object.keys(Pose.curves).forEach(name=>$('curve').add(new Option(name,name)))
  const canvas=$('sprite')
  function layout(){
    $('original').hidden=!comparing()
    $('stage').classList.toggle('comparing',comparing())
    canvas.style.cursor=editing()?'crosshair':'default'
    render()
  }
  $('edit').onclick=()=>{
    $('studio').hidden=editing()
    document.body.classList.toggle('editing',editing())
    $('edit').textContent=editing()?'Preview':'Edit motion'
    if(editing())pause(true)
    else Array.from($('strip').children).forEach((b,i)=>{
      b.draggable=false;b.classList.remove('key');b.lastChild.nodeValue=pad(i+1)
    })
    layout()
  }
  for(const id of ['path','chain','compare'])$(id).onclick=()=>{mark($(id),!pressed(id));layout()}
  $('tool').onchange=$('joint').onchange=()=>{pause(true);render()}
  $('undo').onclick=()=>restore('undo','redo')
  $('redo').onclick=()=>restore('redo','undo')
  $('reset').onclick=()=>{
    checkpoint()
    clip.track[frame]=Pose.empty(clip)[frame]
    if(Pose.delta(clip.track,frame).flat().some(Boolean))clip.track[frame].key=Pose.parent.map(()=>[0,0])
    changed()
  }
  $('key').onclick=()=>{
    checkpoint()
    const r=clip.track[frame]
    r.key=r.key?null:Pose.delta(clip.track,frame)
    changed()
  }
  $('curve').onchange=()=>{
    checkpoint()
    const r=clip.track[frame]
    r.key=Pose.delta(clip.track,frame);r.curve=$('curve').value
    changed()
  }
  $('ticks').onchange=()=>{
    const v=Number($('ticks').value)
    if(!Number.isInteger(v)||v<1||v>99){$('ticks').value=duration(frame);return}
    checkpoint();clip.track[frame].ticks=v;changed()
  }
  canvas.oncontextmenu=e=>{if(editing())e.preventDefault()}
  canvas.onpointerdown=e=>{
    if(!editing()||gesture)return
    e.preventDefault();pause(true)
    const [x,y]=cursor(e),tool=e.button===2?'erase':$('tool').value
    const p=Pose.points(clip,clip.track,frame)
    let i=+$('joint').value
    const dist=a=>Math.hypot(p[a][0]-x,p[a][1]-y)
    if(tool==='anchor'||tool==='pose'){
      p.forEach((_,j)=>{if(dist(j)<dist(i))i=j})
      if(dist(i)>Math.max(2,10*clip.w/canvas.clientWidth))return
      $('joint').value=i
    }
    checkpoint()
    gesture={id:e.pointerId,x,y,i,tool,key:Pose.delta(clip.track,frame),anchors:Pose.origin(clip,clip.track,frame)}
    canvas.setPointerCapture(e.pointerId);stroke(e)
  }
  canvas.onpointermove=e=>{
    if(gesture&&e.buttons===0&&e.pointerType==='mouse')return
    stroke(e)
  }
  canvas.onlostpointercapture=canvas.onpointerup=canvas.onpointercancel=e=>{
    if(gesture?.id!==e.pointerId)return
    gesture=null;changed()
  }
  $('project').onclick=async()=>{
    try{
      const blob=new Blob([JSON.stringify(project())],{type:'application/json'})
      if(window.showSaveFilePicker){
        const file=await window.showSaveFilePicker({suggestedName:'edits.json'})
        const writer=await file.createWritable()
        await writer.write(blob);await writer.close()
      }else{
        const a=document.createElement('a')
        a.href=URL.createObjectURL(blob);a.download='edits.json';a.click()
        setTimeout(()=>URL.revokeObjectURL(a.href),30000)
      }
      dirty=false;notify('Exported edits.json')
    }catch(e){if(e.name!=='AbortError')notify(e.message)}
  }
  $('load').onclick=()=>$('file').click()
  $('file').onchange=async()=>{
    const file=$('file').files[0];$('file').value=''
    if(!file||dirty&&!confirm('Replace unsaved edits?'))return
    try{loadProject(JSON.parse(await file.text()))}catch(e){notify(e.message)}
  }
  window.addEventListener('beforeunload',e=>{if(dirty){e.preventDefault();e.returnValue=true}})
}
