// Les poses sont compilées par lots de tailles variables. Les articulations
// de la pose déterminent seules la profondeur, jamais l'indice dans le lot.
const extrémités={
  farKnee:'farFoot',nearKnee:'nearFoot',
  leftElbow:'leftHand',rightElbow:'rightHand',
  grip:'tip',support:'shield'
}
module.exports=function goblin(g,k,clip){
  const {plans,joints:bind}=clip.meta[k]
  const parents={nearFoot:'nearKnee',farFoot:'farKnee',leftHand:'leftElbow',
    rightHand:'rightElbow',tip:'grip',grip:'elbow',elbow:'shoulder',shield:'support'}
  for(const name in bind)if(!bind[parents[name]]&&name!=='hip')parents[name]='hip'
  const Skeleton=require('./skeleton')
  const rig=new Skeleton(bind,parents),joints=rig.points
  for(const [name,cel] of Object.entries(plans)){
    const a=joints[name],b=joints[extrémités[name]]
    // En garde le gantelet reste de face. À l'armé, le bout du
    // coutelas peut basculer derrière la tête indépendamment du poing.
    if(b)g.segment(a,b)
    else g.layer(a.z)
    rig.strokes(name,cel,(x,y,c)=>{
      if(y<0||y>=g.h)return
      x=(x+g.w)%g.w
      let ink=c
      // Éclat glissant sur le métal poli, selon l'inclinaison du fil.
      if(name==='grip' && b && (c===4||c===10)){
        const dx=b.x-a.x,dy=b.y-a.y
        const t=((x-a.x)*dx+(y-a.y)*dy)/(dx*dx+dy*dy)
        if(t<0.92)ink=Math.abs(t-(0.60+dy/80))<0.09?10:4
      }
      // La pointe lumineuse suit le bord de bronze quand le bouclier
      // se tourne vers la caméra. Le décor gravé reste sur le même plan.
      if(name==='shield' && c===9 && x<a.x && y<a.y){
        const angle=a.z-6
        if(Math.abs(y-a.y+8-angle)<1.1)ink=10
      }
      g.pixel(x,y,ink)
    })
  }
  return joints
}
