// Les plaques rigides gardent leur gravure. Les raccords, les tresses et le
// manche sont reconstruits autour des articulations de la pose courante.
const DwarfArt = (() => {
  const {helmet,whiskers,plate,boot,fist:glove,buckle}=
    typeof module!=='undefined'?require('./kit.json'):DwarfKit
  const shadow = [0,1,1,2,3,4,6,6,7,8,5,7]
  function draw(g,p){
    // Arrondi local après projection pour stabiliser les contours entre poses voisines.
    p=Object.fromEntries(Object.entries(p).map(([id,q])=>[id,q?.x===undefined?q:{x:Math.round(q.x),y:Math.round(q.y),z:q.z}]))
    function stamp(x,y,rows,dark=false,shift=0){
      const u=Math.round(x),v=Math.round(y)
      rows.forEach((row,j)=>{
        const offset=Math.round(shift*j/(rows.length-1))
        for(let i=0;i<row.length;i++){
          if(row[i]===' ')continue
          const c=parseInt(row[i],16)
          g.pixel(u+i+offset,v+j,dark?shadow[c]:c)
        }
      })
    }
    function leg(h,k,f,far){
      // Le harnais libère les bras pendant les deux allures. Garder la
      // genouillère plus étroite que la botte et dégager le tibia.
      const stride=p.stowed
      g.segment(h,k)
      g.limb(h,k,3,0)
      g.limb(h,k,2,far?1:3)
      g.segment(k,f)
      g.limb(k,f,stride?2:3,0)
      g.limb(k,f,stride?1:2,far?6:7)
      g.layer(k.z+1)
      g.disc(k.x,k.y,stride?2:3,0)
      if(stride)stamp(k.x-2,k.y-2,[' 000 ','05430','03220',' 000 '],far)
      else stamp(k.x-2,k.y-2,[' 454 ','54332','33222',' 787 '],far)
      // Une genouillère qui avance en profondeur ne doit pas recouvrir
      // le cuir de la chaussure de la même jambe.
      g.layer(stride?Math.max(f.z+1.25,k.z+1.5):f.z+1.25)
      const angle=(far?p.backTilt:p.tilt)*Math.PI/180
      if(!angle)stamp(f.x-4,f.y-3,boot,far)
      else{
        const co=Math.cos(angle),si=Math.sin(angle)
        for(let y=-7;y<=7;y++)for(let x=-7;x<=7;x++){
          const ink=boot[Math.round(y*co-x*si)+3]?.[Math.round(x*co+y*si)+4]
          if(!ink||ink===' ')continue
          const c=parseInt(ink,16)
          g.pixel(f.x+x,f.y+y,far?shadow[c]:c)
        }
      }
    }
    function arm(s,e,h,far){
      g.segment(s,e)
      g.limb(s,e,3,0)
      g.limb(s,e,2,far?1:3)
      g.segment(e,h)
      g.limb(e,h,3,0)
      g.limb(e,h,2,far?6:7)
      g.line(e.x,e.y-1,h.x,h.y-1,far?7:9)
      g.layer(e.z+.5)
      g.disc(e.x,e.y,2,far?1:2)
      g.rect(e.x-1,e.y-1,3,1,far?3:5)
      // La face bombée des plaques couvre la naissance du bras.
      g.layer(s.z+2)
      stamp(s.x-7,s.y-4,plate,far)
    }
    function fist(h,far){
      g.layer(h.z+2.5)
      stamp(h.x-3,h.y-3,glove,far)
    }
    leg(p.backHip,p.backKnee,p.backFoot,true)
    arm(p.backShoulder,p.backElbow,p.backHand,true)
    fist(p.backHand,true)
    const b=p.hips,s=p.shoulder,t=p.head
    g.layer(b.z)
    const chest={x:(s.x+p.backShoulder.x)/2,y:s.y}
    g.limb({x:b.x,y:b.y-2},chest,7,0)
    g.limb({x:b.x,y:b.y-2},chest,6,2)
    // Écailles claires en haut, bleutées sous la ceinture.
    for(let i=0;i<3;i++){
      const x=Math.round(b.x+(chest.x-b.x)*i/4),y=Math.round(b.y)-3-i*2
      g.rect(x-6,y,12,1,3)
      for(let j=0;j<4;j++)g.pixel(x-5+j*3+i%2,y,4)
    }
    leg(p.hip,p.knee,p.foot,false)
    g.layer(b.z)
    stamp(b.x-7,b.y-3,buckle)
    // Pendant une chute, pivoter la tête autour du cou. Parcourir la
    // grille de destination pour ne pas trouer le profil en diagonale.
    if(p.headAngle){
      const theta=p.headAngle*Math.PI/180,u=Math.cos(theta),v=Math.sin(theta)
      g.layer(t.z+1)
      for(let y=-18;y<=18;y++)for(let x=-18;x<=18;x++){
        const i=Math.round(u*x+v*y),j=Math.round(u*y-v*x)
        const hair=whiskers[j-4]?.[i+8]
        const ink=hair&&hair!==' '?hair:helmet[j+10]?.[i+9]
        if(ink&&ink!==' ')g.pixel(t.x+x,t.y+y,parseInt(ink,16))
      }
    }else{
      g.layer(t.z)
      stamp(t.x-9,t.y-10,helmet)
      g.layer(t.z+1)
      stamp(t.x-8,t.y+4,whiskers,false,p.beard||0)
    }
    arm(s,p.elbow,p.hand,false)
    const a=p.grip,h=p.hammer
    const theta=Math.atan2(h.y-a.y,h.x-a.x)
    const u=Math.cos(theta),v=Math.sin(theta)
    const ratio=5/(Math.hypot(h.x-a.x,h.y-a.y,h.z-a.z)||1)
    const tail={x:a.x-(h.x-a.x)*ratio,y:a.y-(h.y-a.y)*ratio,z:a.z-(h.z-a.z)*ratio}
    g.segment(tail,h)
    g.limb(tail,h,1,0)
    g.line(tail.x,tail.y,h.x,h.y,8)
    g.layer(tail.z)
    g.disc(tail.x,tail.y,1,6)
    g.pixel(tail.x,tail.y,9)
    // Projection inverse du fer dans sa base locale, pour éviter les trous
    // d'une rotation directe. La lumière vient du haut à gauche de l'écran.
    g.layer(h.z)
    for(let y=-6;y<=6;y++)for(let x=-6;x<=6;x++){
      const i=Math.round(x*u+y*v),j=Math.round(y*u-x*v)
      const w=Math.abs(i),l=Math.abs(j)
      if(l>5||w>3||l+w>7)continue
      const light=x+y<0
      let c=light?4:2
      if(w===3||l===5||l+w===7)c=0
      else if(l===4)c=light?10:5
      else if(l===3)c=light?3:1
      else if(w===2)c=light?5:3
      else if(i===0)c=light?9:7
      g.pixel(Math.round(h.x)+x,Math.round(h.y)+y,c)
    }
    g.pixel(h.x,h.y,10)
    fist(p.hand,false)
    if(p.impact>0){
      g.layer(Math.max(h.z,a.z)+1)
      for(const [x,y] of [[-8,-4],[-6,-8],[4,-9],[8,-5],[9,0],[-8,2]]){
        const d=1.5-.6*p.impact
        g.line(h.x+x*d,h.y+y*d,h.x+x*(d+.25),h.y+y*(d+.25),p.impact>.5?10:9)
      }
    }
  }
  return {draw}
})()
if(typeof module!=='undefined')module.exports=DwarfArt
