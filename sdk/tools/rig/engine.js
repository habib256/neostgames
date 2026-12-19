// Squelette orthographique en coordonnées flottantes. Les longueurs sont
// conservées dans l'espace, avant projection et arrondi par le rastériseur.
const Rig = (() => {
  const rad=Math.PI/180
  const vec=(x,y,z=0)=>({x,y,z})
  const add=(a,b)=>vec(a.x+b.x,a.y+b.y,a.z+b.z)
  const scale=(a,k)=>vec(a.x*k,a.y*k,a.z*k)
  const diff=(a,b)=>add(a,scale(b,-1))
  const length=a=>Math.hypot(a.x,a.y,a.z)
  const clamp=(n,lo,hi)=>Math.max(lo,Math.min(n,hi))
  const polar=(r,a,b=0)=>vec(r*Math.cos(a*rad)*Math.cos(b*rad),r*Math.sin(a*rad)*Math.cos(b*rad),r*Math.sin(b*rad))
  // Triangle à deux segments. La flexion maximale limite le repli sur soi.
  // Le pivot autour de l'axe racine-cible choisit le plan du coude/genou.
  function ik(start,goal,a,b,bend,flex=160){
    const direction=diff(goal,start),dist=length(direction)
    const axis=dist>1e-8?scale(direction,1/dist):vec(0,1)
    const d=clamp(dist,Math.sqrt(a*a+b*b+2*a*b*Math.cos(flex*rad)),a+b)
    const h=Math.hypot(axis.x,axis.y)
    const across=h<1e-8?vec(1,0):vec(-axis.y/h,axis.x/h)
    const depth=vec(-axis.z*across.y,axis.z*across.x,axis.x*across.y-axis.y*across.x)
    const pole=add(scale(across,Math.cos(bend*rad)),scale(depth,Math.sin(bend*rad)))
    const u=(d*d+a*a-b*b)/(2*d)
    const joint=add(start,add(scale(axis,u),scale(pole,Math.sqrt(Math.max(0,a*a-u*u)))))
    return {joint,end:add(start,scale(axis,d)),miss:Math.abs(dist-d)}
  }
  function solve(t,m){
    const hips=vec(...t.hips),hip=add(hips,vec(m.width,0,m.depth)),backHip=add(hips,vec(-m.width,0,-m.depth))
    const torso=add(hips,polar(m.spine,t.lean-90))
    const side=polar(m.span,t.roll,t.turn)
    const shoulder=add(torso,side),backShoulder=diff(torso,side)
    const head=add(torso,polar(m.neck,t.nod-90))
    const arm=ik(shoulder,vec(...t.hand),...m.arm,t.elbow)
    const far=ik(backShoulder,vec(...t.backHand),...m.arm,t.backElbow)
    const leg=ik(hip,vec(...t.foot),...m.leg,t.knee)
    const rear=ik(backHip,vec(...t.backFoot),...m.leg,t.backKnee)
    // En déplacement libre, l’arme est solidaire du harnais.
    const grip=t.stowed&&m.mount?add(hips,vec(...m.mount)):arm.end
    const hammer=add(grip,polar(m.weapon,t.angle,t.pitch))
    return {hips,hip,backHip,torso,head,shoulder,backShoulder,
      hand:arm.end,elbow:arm.joint,backHand:far.end,backElbow:far.joint,
      foot:leg.end,knee:leg.joint,backFoot:rear.end,backKnee:rear.joint,grip,hammer,
      stowed:!!t.stowed,beard:t.beard,impact:t.impact,tilt:t.tilt||0,backTilt:t.backTilt||0,miss:{hand:arm.miss,backHand:far.miss,foot:leg.miss,backFoot:rear.miss}}
  }
  // Les clés décrivent des cibles, jamais des images. L'interpolation précède
  // la résolution des contraintes. Le dernier intervalle boucle sur la première clé.
  // L'arc court évite un tour complet à la traversée de ±180 degrés.
  const angles=new Set(['angle','pitch','turn','lean','roll','nod','elbow','backElbow','knee','backKnee','tilt','backTilt'])
  function arc(d){
    const v=d%360
    return v>180?v-360:v< -180?v+360:v
  }
  // Hermite monotone. Les tangentes s'annulent aux extrema et conservent
  // l'élan entre clés de même sens sans dépassement de la cible.
  function tangent(a,b){
    return a*b<=0?0:2*a*b/(a+b)
  }
  function duration(c,k){return c.durations?.[k]??c.ticks}
  function contact(c,k,id){
    return c.plants?.find(p=>p.id===id&&k>=p.start&&k<=p.end)
  }
  function sample(clip,k){
    const n=clip.n
    k=((k%n)+n)%n
    const keys=Object.keys(clip.keys).map(Number).sort((a,b)=>a-b)
    const m=keys.length,idx=keys.findIndex(i=>i>k)
    const j=idx<0?m:idx
    const at=i=>keys[(i+2*m)%m]+Math.floor(i/m)*n
    const row=i=>clip.keys[(i%n+n)%n]
    const prev=at(j-2),a=at(j-1),b=at(j),next=at(j+1)
    const first=row(a),last=row(b),curve=first.ease
    const u=(k-a)/(b-a),v=curve==='hold'?0:curve==='smooth'?u*u*(3-2*u):u
    const out={ease:curve}
    for(const name in first){
      if(name==='ease')continue
      const x=first[name],y=last[name]
      const sub=angles.has(name)?arc:d=>d
      function mix(start,end,i){
        const d=sub(end-start)
        if(curve!=='flow')return start+d*v
        const value=q=>i===undefined?row(q)[name]:row(q)[name][i]
        const speed=d/(b-a)
        const left=tangent(sub(start-value(prev))/(a-prev),speed)
        const right=tangent(speed,sub(value(next)-end)/(next-b))
        return start+d*u*u*(3-2*u)+(b-a)*u*(1-u)*((1-u)*left-u*right)
      }
      out[name]=Array.isArray(x)?x.map((value,i)=>mix(value,y[i],i)):mix(x,y)
    }
    // Pendant l'appui, la chaussure suit le sol indépendamment des clés du buste.
    if(clip.locked)for(const id of ['foot','backFoot']){
      const p=contact(clip,k,id)
      if(p){
        out[id]=[p.x-(k-p.start)*clip.travel,p.y,p.z]
        out[id==='foot'?'tilt':'backTilt']=0
      }
    }
    return out
  }
  function load(doc,asset){
    // Les projets de la première version ne contiennent que trois gestes.
    if(doc.version===1&&doc.clips&&asset.clips.Run&&!Object.hasOwn(doc.clips,'Run')&&
       ['Guard','Walk','Charged smash'].every(id=>doc.clips[id]))doc.clips.Run=structuredClone(asset.clips.Run)
    for(const c of Object.values(doc.clips))for(const t of Object.values(c.keys)){
      if(asset.model.mount&&!Object.hasOwn(t,'stowed'))t.stowed=0
      if(!Object.hasOwn(t,'tilt'))t.tilt=0
      if(!Object.hasOwn(t,'backTilt'))t.backTilt=0
    }
    Rig.validate(doc,asset)
    return doc
  }
  return {vec,add,diff,scale,length,polar,ik,solve,sample,clamp,duration,contact,load}
})()
if(typeof module!=='undefined')module.exports=Rig

// Un projet ne peut modifier ni les dimensions ni les longueurs du modèle.
Rig.validate=function(doc,asset){
  const valid=(n,min,max)=>Number.isFinite(n)&&n>=min&&n<=max
  function check(test){if(!test)throw Error('Invalid rig or incompatible motion')}
  check(doc.version===1&&doc.actor===asset.name&&doc.clips&&Object.keys(doc.clips).length===Object.keys(asset.clips).length)
  for(const [name,ref] of Object.entries(asset.clips)){
    const c=doc.clips[name],template=ref.keys[0]
    check(c&&c.n===ref.n&&Number.isInteger(c.ticks)&&valid(c.ticks,1,40)&&Object.keys(c.keys).length>0)
    if(c.durations!==undefined)check(Array.isArray(c.durations)&&c.durations.length===c.n&&
      c.durations.every(d=>Number.isInteger(d)&&valid(d,1,40)))
    if(c.locked!==undefined)check(typeof c.locked==='boolean')
    if(c.plants!==undefined||c.locked||c.travel!==undefined){
      check(JSON.stringify(c.plants)===JSON.stringify(ref.plants)&&c.travel===ref.travel)
    }
    for(const [i,t] of Object.entries(c.keys)){
      check(String(+i)===i&&Number.isInteger(+i)&&valid(+i,0,c.n-1)&&Object.keys(t).length===Object.keys(template).length)
      for(const [field,value] of Object.entries(template)){
        const v=t[field]
        if(field==='stowed')check((v===0||v===1)&&v===c.keys[Object.keys(c.keys)[0]].stowed)
        else if(field==='ease')check(['linear','smooth','flow','hold'].includes(v))
        else if(Array.isArray(value))check(Array.isArray(v)&&v.length===3&&v.every(x=>valid(x,-128,128)))
        else check(valid(v,-720,720))
      }
    }
  }
}
