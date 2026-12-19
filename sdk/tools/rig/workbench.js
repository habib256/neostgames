function workbench(asset,art){
  const $=id=>document.getElementById(id)
  const {solve,sample,clamp,duration,contact}=Rig
  const model=asset.model
  const labels={hips:'Hips',shoulder:'Torso',head:'Head',elbow:'Elbow',hand:'Hand',hammer:'Weapon',
    foot:'Boot',knee:'Knee',backHand:'Far hand',backElbow:'Far elbow',backFoot:'Far boot',backKnee:'Far knee'}
  const bones=['hips torso','torso head','torso shoulder','shoulder elbow','elbow hand','grip hammer',
    'torso backShoulder','backShoulder backElbow','backElbow backHand','hips hip','hip knee','knee foot',
    'hips backHip','backHip backKnee','backKnee backFoot'].map(s=>s.split(' '))
  const params={foot:['foot','tilt'],backFoot:['backFoot','backTilt'],hips:['hips'],shoulder:['lean','turn','roll'],head:['nod','beard'],hammer:['angle','pitch','impact']}
  const colors=asset.palette.map(s=>s.split('').map(v=>Number(v)*34))
  const rig={version:1,actor:asset.name,clips:structuredClone(asset.clips)}
  const canvas=$('view'),stage=$('stage'),undo=[],redo=[]
  let name=Object.keys(rig.clips)[0],k=0,joint='hand',playing=true,dirty=false,drag=null,source=null
  let cache=[],last=0,elapsed=0,scale=1,ox=0,oy=0,panX=0,panY=0
  const clip=()=>rig.clips[name],target=()=>sample(clip(),k)
  const active=id=>$(id).classList.contains('active')
  const status=msg=>$('status').textContent=msg
  function make(parent,tag,text){
    const e=document.createElement(tag);e.textContent=text;$(parent).append(e);return e
  }
  function generate(t){
    const pose=solve(t,model),g=new Raster(64,48)
    art.draw(g,pose)
    const sprite=document.createElement('canvas')
    sprite.width=64;sprite.height=48
    const ctx=sprite.getContext('2d'),image=ctx.createImageData(64,48)
    g.pixels.forEach((v,i)=>{if(v>=0)image.data.set([...colors[v],255],4*i)})
    ctx.putImageData(image,0,0)
    return {pose,sprite,clipped:g.clipped}
  }
  function at(i){return cache[i]??=generate(sample(clip(),i))}
  function copy(to,sprite){
    const ctx=to.getContext('2d')
    ctx.clearRect(0,0,64,48);ctx.drawImage(sprite,0,0)
  }
  function snapshot(){return JSON.stringify({name,k,clips:rig.clips})}
  function begin(){
    playing=false;elapsed=0
    undo.push(snapshot());if(undo.length>80)undo.shift()
    redo.length=0
  }
  function restore(from,to){
    if(!from.length)return
    to.push(snapshot())
    const saved=JSON.parse(from.pop())
    rig.clips=saved.clips;playing=false;dirty=true;status('Unsaved')
    select(saved.name,saved.k)
  }
  function changed(){
    dirty=true;status('Unsaved');cache=[];timeline();render()
  }
  function step(i){k=(i+clip().n)%clip().n;elapsed=0;playing=false;render()}
  function pinned(id){
    const c=clip()
    return c.locked&&contact(c,k,id)
  }
  function timeline(){
    $('frames').replaceChildren()
    const c=clip()
    let total=0
    const longest=Math.max(...Array.from({length:c.n},(_,i)=>duration(c,i)))
    for(let i=0;i<c.n;i++){
      const b=make('frames','button','')
      const thumb=document.createElement('canvas');thumb.width=64;thumb.height=48
      copy(thumb,at(i).sprite);b.append(thumb,String(i+1).padStart(2,'0'))
      const time=duration(c,i)
      total+=time
      const bar=document.createElement('span')
      bar.className='timing';bar.style.width=(85*time/longest)+'%';b.append(bar)
      const plant=c.locked&&c.plants.find(p=>i>=p.start&&i<=p.end)
      if(plant){
        const tag=document.createElement('span')
        tag.className='contact';tag.textContent='▰';b.append(tag)
      }
      const invalid=at(i).clipped||Object.values(at(i).pose.miss).some(d=>d>.01)
      b.classList.toggle('fault',!!invalid)
      b.title=time+' ticks · '+time*20+' ms'+(plant?' · '+labels[plant.id]+' planted':'')+(invalid?' · Check pose':'')
      b.onclick=()=>step(i);b.draggable=!!c.keys[i];thumb.draggable=false
      b.classList.toggle('key',b.draggable)
      b.ondragstart=e=>{source=i;e.dataTransfer.setData('text/plain',String(i));playing=false}
      b.ondragover=e=>{if(source!==null){e.preventDefault();b.classList.add('drop')}}
      b.ondragleave=()=>b.classList.remove('drop')
      b.ondragend=()=>{source=null;b.classList.remove('drop')}
      b.ondrop=e=>{
        e.preventDefault();b.classList.remove('drop')
        if(source===null||source===i)return
        begin()
        const previous=c.keys[i];c.keys[i]=c.keys[source]
        if(previous)c.keys[source]=previous
        else delete c.keys[source]
        source=null;k=i;changed()
      }
    }
    $('count').textContent=Object.keys(c.keys).length+' keys / '+c.n+' frames · '+(total/50).toFixed(2)+' s at 1×'
    copy($('clips').querySelector('.active canvas'),at(0).sprite)
  }
  function select(next,i=0){
    name=next;k=i;cache=[];elapsed=0;panX=panY=0
    $('name').textContent=name
    $('plant').hidden=!clip().plants
    for(const b of $('clips').children)b.classList.toggle('active',b.textContent===name)
    timeline();render()
  }
  function choose(id){
    joint=id
    $('selected').textContent=labels[id]
    for(const b of $('joints').children)b.classList.toggle('active',b.textContent===labels[id])
    $('fields').replaceChildren()
    for(const field of params[id]||[id]){
      const triple=Array.isArray(target()[field])
      for(const axis of triple?[0,1,2]:[null]){
        const label=make('fields','label',triple?'XYZ'[axis]:field)
        const input=document.createElement('input')
        input.type='number';input.step='any';input.field=field;input.axis=axis
        label.append(input)
        input.onfocus=()=>{playing=false;render()}
        input.onchange=()=>{
          const t=target(),x=input.valueAsNumber
          if(Number.isFinite(x)){
            begin()
            if(triple)t[field][axis]=clamp(x,-128,128)
            else t[field]=clamp(x,-720,720)
            clip().keys[k]=t;changed()
          }
          input.blur()
        }
      }
    }
  }
  function render(){
    const t=target(),{pose:p,sprite,clipped}=at(k),c=clip()
    const w=canvas.width=stage.clientWidth,h=canvas.height=stage.clientHeight
    const ctx=canvas.getContext('2d');ctx.imageSmoothingEnabled=false
    scale=+$('zoom').value||Math.max(1,Math.floor(Math.min(w/64,h/48)))
    panX=clamp(panX,-Math.max(0,32*scale-w/2),Math.max(0,32*scale-w/2))
    panY=clamp(panY,-Math.max(0,24*scale-h/2),Math.max(0,24*scale-h/2))
    ox=Math.round(w/2-32*scale+panX);oy=Math.round(h/2-24*scale+panY)
    ctx.translate(ox,oy)
    const xy=a=>[(a.x+.5)*scale,(a.y+.5)*scale]
    ctx.strokeStyle='#a1b7c833';ctx.strokeRect(0,0,64*scale,48*scale)
    ctx.fillStyle='#78d3c278';ctx.fillRect(0,44*scale,64*scale,1)
    if(c.travel){
      // Les repères défilent à la vitesse du sol du jeu.
      for(let x=-(k*c.travel%8);x<64;x+=8){
        if(x<0)continue
        ctx.fillStyle='#88b8c2';ctx.fillRect(x*scale,44*scale,1,scale*.65)
      }
      for(const id of ['foot','backFoot'])if(pinned(id)){
        ctx.fillStyle=p.miss[id]>.01?'#ff7338':'#87edca'
        ctx.fillRect(Math.round(p[id].x-3)*scale,44*scale,8*scale,3)
      }
    }
    if(active('ghost')){ctx.globalAlpha=.25;ctx.drawImage(at((k+c.n-1)%c.n).sprite,0,0,64*scale,48*scale);ctx.globalAlpha=1}
    ctx.drawImage(sprite,0,0,64*scale,48*scale)
    if(active('grid')){
      ctx.fillStyle='#a6ceea26'
      for(let x=0;x<64;x++)ctx.fillRect(x*scale,0,1,48*scale)
      for(let y=0;y<48;y++)ctx.fillRect(0,y*scale,64*scale,1)
    }
    if(active('path')){
      ctx.strokeStyle='#ffbe69';ctx.beginPath()
      for(let i=0;i<c.n;i++)ctx.lineTo(...xy(at(i).pose[joint]))
      ctx.stroke()
      for(let i=0;i<c.n;i++){
        const [x,y]=xy(at(i).pose[joint])
        ctx.fillStyle='#ffbe69';ctx.fillRect(x-2,y-2,4,4)
      }
    }
    if(active('rig')){
      for(const [a,b] of bones){
        ctx.beginPath();ctx.moveTo(...xy(p[a]));ctx.lineTo(...xy(p[b]))
        ctx.strokeStyle=p[b].z<0?'#abacfe':'#7cffd6';ctx.lineWidth=1.6
        ctx.setLineDash(p[b].z<0?[3,3]:[]);ctx.stroke()
      }
      ctx.setLineDash([])
      for(const id of Object.keys(labels)){
        ctx.beginPath();ctx.arc(...xy(p[id]),id===joint?6:4,0,2*Math.PI)
        ctx.fillStyle=p.miss[id]>.01?'#ff7338':id===joint?'#ffcb71':p[id].z<0?'#b8baff':'#89ffde'
        ctx.fill();ctx.strokeStyle='#102536';ctx.stroke()
      }
    }
    copy($('tiny'),sprite);copy($('double'),sprite)
    for(const input of $('fields').querySelectorAll('input')){
      input.disabled=!!pinned(joint)
      const value=t[input.field]
      if(document.activeElement!==input)input.value=+(input.axis===null?value:value[input.axis]).toFixed(4)
    }
    const warn=Object.keys(p.miss).filter(id=>p.miss[id]>.01).map(id=>labels[id])
    $('info').textContent=clipped?'Sprite outside frame':warn.length?'Reach limit · '+warn.join(', '):
      'XYZ　'+[p[joint].x,p[joint].y,p[joint].z].map(x=>x.toFixed(2)).join('  ')
    $('plant').classList.toggle('active',!!c.locked)
    if(pinned(joint)&&!warn.length&&!clipped)$('info').textContent='Ground lock · disable Plant feet to edit'
    $('badge').textContent=(k+1)+' / '+c.n+'　'+scale+'×'
    $('play').textContent=playing?'Pause':'Play'
    const cycle=Array.from({length:c.n},(_,i)=>duration(c,i)).reduce((a,b)=>a+b)
    $('fps').textContent=(50*c.n*Number($('speed').value)/cycle).toFixed(1)+' fps avg'
    $('key').textContent=c.keys[k]?'Drop key':'Set key'
    $('key').disabled=!!c.keys[k]&&Object.keys(c.keys).length===1
    $('ease').value=t.ease
    if(document.activeElement!==$('ticks'))$('ticks').value=duration(c,k)
    $('undo').disabled=!undo.length;$('redo').disabled=!redo.length
    const strip=$('frames')
    strip.querySelector('.active')?.classList.remove('active')
    const b=strip.children[k];b.classList.add('active')
    const r=b.getBoundingClientRect(),v=strip.getBoundingClientRect()
    if(r.left<v.left||r.right>v.right)strip.scrollLeft+=r.left-v.left+(r.width-v.width)/2
  }
  function place(t,point,x,y){
    const p=solve(t,model),angle=a=>Math.atan2(y-a.y,x-a.x)*180/Math.PI
    if(Array.isArray(t[point])){
      t[point][0]=clamp(Math.round(x*256)/256,-128,128)
      t[point][1]=clamp(Math.round(y*256)/256,-128,128)
    }else if(point==='hammer')t.angle=angle(p.grip)
    else if(point==='head')t.nod=angle(p.torso)+90
    else if(point==='shoulder'){
      const d=Rig.diff(p.shoulder,p.torso)
      t.lean=clamp(Math.atan2(x-d.x-p.hips.x,p.hips.y-y+d.y)*180/Math.PI,-80,80)
    }else{
      // Rotation du plan de pliage autour du segment reliant les extrémités.
      const [a,b]=({elbow:['shoulder','hand'],backElbow:['backShoulder','backHand'],
        knee:['hip','foot'],backKnee:['backHip','backFoot']})[point]
      const theta=t[point]*Math.PI/180
      const axis=Rig.diff(p[b],p[a]),off=Rig.diff(p[point],p[a])
      const f=(axis.x*off.x+axis.y*off.y+axis.z*off.z)/Rig.length(axis)**2
      const center=Rig.add(p[a],Rig.scale(axis,f)),radius=Rig.length(Rig.diff(p[point],center))
      const q=((y-center.y)*axis.x-(x-center.x)*axis.y)/(Math.hypot(axis.x,axis.y)*radius||1)
      t[point]=Math.acos(clamp(q,-1,1))*180/Math.PI*(Math.sin(theta)<0?-1:1)
    }
    clip().keys[k]=t;cache=[]
  }
  function pointer(e){
    const b=canvas.getBoundingClientRect()
    return [(e.clientX-b.left-ox)/scale-.5,(e.clientY-b.top-oy)/scale-.5]
  }
  canvas.onpointerdown=e=>{
    if(!active('rig')||drag)return
    const [x,y]=pointer(e),p=at(k).pose
    const distance=id=>Math.hypot(x-p[id].x,y-p[id].y)
    let id=joint
    for(const j of Object.keys(labels))if(distance(j)<distance(id))id=j
    if(distance(id)*scale>13)return
    choose(id)
    if(pinned(id)){playing=false;render();return}
    playing=false;elapsed=0
    drag={id:e.pointerId,x:p[id].x-x,y:p[id].y-y}
    canvas.setPointerCapture(e.pointerId);render()
  }
  canvas.onpointermove=e=>{
    if(drag?.id!==e.pointerId)return
    const [x,y]=pointer(e)
    if(!drag.moved){begin();drag.moved=true}
    place(target(),joint,x+drag.x,y+drag.y);render()
  }
  canvas.onlostpointercapture=canvas.onpointerup=canvas.onpointercancel=e=>{
    if(drag?.id!==e.pointerId)return
    const moved=drag.moved;drag=null;if(moved)changed()
  }
  canvas.onwheel=e=>{
    if(!$('zoom').selectedIndex)return
    e.preventDefault();panX-=e.shiftKey?e.deltaY:e.deltaX;panY-=e.shiftKey?0:e.deltaY;render()
  }
  window.onkeydown=e=>{
    if(drag||e.target.matches?.('input,select')||e.metaKey||e.ctrlKey||e.altKey)return
    if(e.key===' ')$('play').click()
    else if(e.key==='['||e.key===']')step(k+(e.key==='['?-1:1))
    else if(e.key.startsWith('Arrow')){
      if(pinned(joint)){e.preventDefault();return}
      const p=at(k).pose[joint],delta=e.shiftKey?.125:1
      begin();place(target(),joint,p.x+delta*((e.key==='ArrowRight')-(e.key==='ArrowLeft')),
        p.y+delta*((e.key==='ArrowDown')-(e.key==='ArrowUp')));changed()
    }else return
    e.preventDefault()
  }
  for(const id of ['rig','path','ghost','grid'])$(id).onclick=()=>{$(id).classList.toggle('active');render()}
  $('play').onclick=()=>{playing=!playing;elapsed=0;render()}
  $('prev').onclick=()=>step(k-1);$('next').onclick=()=>step(k+1)
  $('key').onclick=()=>{
    begin()
    if(clip().keys[k])delete clip().keys[k]
    else clip().keys[k]=target()
    changed()
  }
  $('ease').onchange=()=>{begin();clip().keys[k]={...target(),ease:$('ease').value};changed()}
  $('ticks').onfocus=()=>{playing=false;render()}
  $('ticks').onchange=()=>{
    begin()
    const c=clip()
    c.durations??=Array(c.n).fill(c.ticks)
    c.durations[k]=clamp(Math.round(+$('ticks').value),1,40)
    $('ticks').blur();changed()
  }
  $('all').onclick=()=>{begin();clip().ticks=duration(clip(),k);delete clip().durations;changed()}
  $('plant').onclick=()=>{begin();clip().locked=!clip().locked;changed()}
  $('speed').onchange=$('zoom').onchange=render
  $('undo').onclick=()=>restore(undo,redo);$('redo').onclick=()=>restore(redo,undo)
  $('reset').onclick=()=>{begin();rig.clips[name]=structuredClone(asset.clips[name]);changed()}
  function download(blob,file){
    const a=document.createElement('a')
    a.href=URL.createObjectURL(blob);a.download=file;a.click()
    setTimeout(()=>URL.revokeObjectURL(a.href),30000)
  }
  $('save').onclick=()=>{
    Rig.validate(rig,asset)
    download(new Blob([JSON.stringify(rig,null,2)],{type:'application/json'}),'forge.json')
    dirty=false;status('Rig exported')
  }
  $('export').onclick=()=>{
    const sheet=document.createElement('canvas')
    sheet.width=64*clip().n;sheet.height=48
    for(let i=0;i<clip().n;i++)sheet.getContext('2d').drawImage(at(i).sprite,i*64,0)
    sheet.toBlob(blob=>download(blob,name+'.png'))
  }
  $('open').onclick=()=>$('file').click()
  $('file').onchange=async()=>{
    const file=$('file').files[0];$('file').value=''
    if(!file||dirty&&!confirm('Replace unsaved rig?'))return
    try{
      const data=JSON.parse(await file.text())
      Rig.load(data,asset);rig.clips=data.clips
      undo.length=redo.length=0;dirty=false
      for(const b of $('clips').children)copy(b.firstChild,generate(sample(rig.clips[b.textContent],0)).sprite)
      select(name);status('Rig loaded')
    }catch(e){status(e.message)}
  }
  $('actor').textContent=asset.name
  for(const [id,c] of Object.entries(rig.clips)){
    const b=make('clips','button',id),image=generate(sample(c,0)).sprite
    b.prepend(image);b.onclick=()=>select(id)
  }
  for(const [id,label] of Object.entries(labels))make('joints','button',label).onclick=()=>{playing=false;choose(id);render()}
  colors.slice(0,12).forEach(rgb=>make('palette','b','').style.background='rgb('+rgb.join(',')+')')
  choose(joint);select(name)
  window.onresize=render
  window.onbeforeunload=e=>{if(dirty){e.preventDefault();e.returnValue=true}}
  function tick(now){
    if(playing){
      elapsed+=Math.min(now-last,100)*Number($('speed').value)
      const c=clip(),previous=k
      while(elapsed>=duration(c,k)*20){
        elapsed-=duration(c,k)*20
        k=(k+1)%c.n
      }
      if(previous!==k)render()
    }
    last=now;requestAnimationFrame(tick)
  }
  requestAnimationFrame(tick)
}
