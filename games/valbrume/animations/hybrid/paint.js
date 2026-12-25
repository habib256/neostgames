// Les positions KayKit donnent les appuis et les axes principaux.
// Les clés dessinées règlent l'amplitude, les contours et les décalages
// de la tête, du tissu et des poings, indépendamment des os 3D.
const cels=Object.fromEntries(Object.entries(require('./cels')).map(([id,s])=>[id,s.trim().split('\n')]))
const dark='011223667854'
const round=Math.round
const tracks={
  Walk:{
    body:[0,1,1,0,0,-1,-1,0],head:[0,0,1,1,0,0,-1,-1],
    chin:[0,1,0,-1,-2,-1,0,0],
    fist:[[-8,1],[-9,1],[-8,2],[-5,3],[-1,4],[4,4],[8,2],[10,0],
          [10,-1],[9,-1],[7,1],[4,3],[1,4],[-3,4],[-6,3],[-8,2]],
    boot:['botte','botte','botte','botte','botte','botte','botte','botte',
          'botte','pointe','pointe','pointe','botte','talon','talon','talon']},
  Run:{
    body:[0,2,2,1,-1,-2,-2,-1],head:[-1,0,2,2,0,-1,-2,-2],
    chin:[-2,0,1,0,-2,-3,-4,-4],
    fist:[[-10,1],[-11,1],[-9,2],[-5,3],[0,4],[6,2],[10,-1],[13,-4],
          [14,-4],[13,-4],[12,-2],[10,0],[7,2],[2,4],[-4,4],[-8,2]],
    boot:['botte','botte','botte','botte','botte','botte','pointe','repli',
          'repli','repli','pointe','pointe','botte','talon','talon','talon']}
}
function between(list,k){
  const i=Math.floor(k/2)%list.length,a=list[i],b=list[(i+1)%list.length]
  return k%2?(a+b)/2:a
}
function paint(g,pose,action,k){
  const p=structuredClone(pose),cycle=tracks[action],fast=action==='Run'
  const fall=action==='Death tumble',jump=action==='Battle jump',hit=action==='Charged smash'
  const dive=action==='Diving hammer',rise=action==='Uppercut'
  const airborne=jump||dive||action==='Jump'
  const phase=dive?k+7:k
  const body=cycle?between(cycle.body,k):0
  const chin=rise||action==='Jump'?p.beard:jump||dive?[0,1,2,1,0,-1,-2,-2,-1,0,1,2,3,2,1,0][phase]:cycle?between(cycle.chin,k):hit?[0,1,1,2,2,2,1,-3,-4,-1,2,2,1,1,0,0][k]:0
  if(cycle){
    p.hips.y+=body
    p.head.y=Math.max(12,p.head.y+between(cycle.head,k)+1)
    p.head.x+=fast?2:1
    for(const far of [false,true]){
      const arm=far?'backHand':'hand',slot=far?'backShoulder':'shoulder'
      const phase=(k+(far?16:0))%32
      p[slot].x+=(far?2:-2)+(fast?1:0)
      p[slot].y+=body
      for(const [j,key] of ['x','y'].entries()){
        const delta=between(cycle.fist.map(row=>row[j]),phase)
        p[arm][key]+=delta*(key==='x'?.65:1)
      }
    }
  }
  if(jump||dive)require('./jump').pose(p,k,dive)
  if(hit&&k>=2&&k<=7){
    // L'épaule pivote avec le buste. Le bras se déplie vers l'arrière
    // et la main libre équilibre le poids du fer avant de revenir au manche.
    // Bassin, tête, épaule, poing, angle du manche, main libre, épaule opposée.
    const [x,h,sx,sy,wx,wy,deg,fx,fy,bx,by]=[
      [27,30,24,22,22,19,-115,35,22,27,20],
      [26,30,23,22,16,15,-135,39,23,29,21],
      [26,30,22,21,10,19,-109,43,24,32,23],
      [26,30,21,20,9,21,-105,44,25,33,24],
      [27,31,21,19,9,19,-105,42,23,32,22],
      [29,33,33,23,43,20,-60,38,20,26,19]
    ][k-2]
    const set=(joint,x,y)=>Object.assign(p[joint],{x,y})
    set('hips',x,p.hips.y)
    set('head',h,p.head.y)
    set('shoulder',sx,sy)
    set('hand',wx,wy)
    const angle=deg*Math.PI/180
    set('hammer',wx+13*Math.cos(angle),wy+13*Math.sin(angle))
    set('backShoulder',bx,by)
    set('backHand',fx,fy)
    set('backElbow',(bx+fx)/2,fy+2)
    // Coude abaissé au départ, presque dans l'axe à pleine extension.
    const dx=wx-sx,dy=wy-sy,d=Math.hypot(dx,dy)
    const bend=Math.sqrt(Math.max(0,36-d*d/4))
    set('elbow',(sx+wx)/2+dy*bend/d,(sy+wy)/2-dx*bend/d)
  }else if(hit){
    const dx=k===1?-1:k===8||k===9?2:k===10?1:0
    const dy=k>=8&&k<=10?10-k:0
    for(const id of ['hand','backHand','hammer']){
      p[id].x+=dx
      p[id].y+=dy
    }
  }
  if(cycle){
    p.hammer.y+=body
    p.hammer.x-=fast?1:0
  }
  // Garder la cheville sous le tibia. Le talon se lève au transfert
  // du poids, la pointe reste au même pixel jusqu’au retour en garde.
  const heel=hit?[0,0,0,0,0,0,0,1,2,2,2,1,1,0,0,0][k]:0
  if(hit){
    Object.assign(p.backFoot,{x:21+heel,y:39-heel})
    Object.assign(p.backKnee,{x:[24,24,23,23,22,22,23,25,27,27,27,26,25,25,24,24][k],y:34+heel})
  }
  const b=p.hips,h=p.head
  // Coordonnées entières uniquement au dernier passage.
  function cel(id,x,y,shade=false,angle=0,ox=0,oy=0){
    const rows=cels[id],co=Math.cos(angle*Math.PI/180),si=Math.sin(angle*Math.PI/180)
    function ink(i,j,u,v){
      const drift=id==='barbe'?round(chin*Math.max(0,j-3)/12):0
      const column=i-drift
      let c=rows[j]?.[column]
      if(id==='barbe'){
        if(hit&&k>=6&&k<=9)c=cels.cri[j-1]?.[column-7]??c
      }
      if(c&&c!=='.')g.pixel(round(x)+u,round(y)+v,parseInt(shade?dark[parseInt(c,16)]:c,16))
    }
    if(!angle&&id!=='barbe')rows.forEach((s,j)=>{for(let i=0;i<s.length;i++)ink(i,j,i-ox,j-oy)})
    else for(let v=-25;v<=25;v++)for(let u=-25;u<=25;u++)
      ink(round(u*co+v*si)+ox,round(v*co-u*si)+oy,u,v)
  }
  function link(a,b,r,lo,hi){
    const line=(w,c)=>g.limb({...a,z:0},{...b,z:0},w,c)
    line(r,0);line(r-1,lo)
    g.line(a.x-1,a.y-1,b.x-1,b.y-1,hi)
  }
  function boot(far){
    const foot=far?p.backFoot:p.foot
    if(hit&&far){
      cel(['appui','pousse','pivot'][heel],15,36,true)
      return
    }
    const n=(k+(far?16:0))%32
    let shape=cycle?cycle.boot[Math.floor(n/2)]:'botte'
    if(airborne&&phase>=4&&phase<=10)shape=far?'repli':phase<8?'pointe':'talon'
    if(foot.y>=39.5)shape='botte'
    if(shape==='pointe'&&foot.y>38)shape='botte'
    const down={botte:3,talon:3,pointe:4,repli:5}[shape]
    const y=foot.y>=39.5?40:Math.min(42-down,round(foot.y))
    cel(shape,foot.x-4,y-(cels[shape].length-1-down),far)
  }
  function leg(far){
    const knee=far?p.backKnee:p.knee,foot=far?p.backFoot:p.foot
    link({x:b.x+(far?-2:2),y:b.y+2},knee,3,far?1:2,far?2:3)
    link(knee,foot,3,far?6:7,far?7:8)
    cel('genou',knee.x-3,knee.y-2,far)
    boot(far)
  }
  function arm(far){
    const a=far?p.backShoulder:p.shoulder,w=far?p.backHand:p.hand
    const e=far?p.backElbow:p.elbow
    if(cycle){
      e.x=(a.x+w.x)*.5-(fast?3:2)
      e.y=Math.min(32,Math.max(a.y+4,w.y+(fast?2:0)))
    }
    link(a,e,3,far?1:2,far?2:3)
    link(e,w,3,far?6:7,far?7:9)
    cel('brassard',e.x*.68+w.x*.32-4,e.y*.68+w.y*.32-3,far)
    cel('epaule',a.x,a.y,far,0,6,4)
    cel(w.y<a.y?'gantHaut':'poing',w.x-4,w.y-3,far)
  }
  if(fall){
    require('./fall')(g,p,k,cel,link)
    return p
  }
  g.layer(0)
  if(hit&&k===7){
    // Traînée d'une seule pose au franchissement de la visière.
    for(const [x,y,length,ink] of [[15,5,4,4],[20,4,7,5],[28,3,8,10],[37,4,5,5],[32,5,6,4]]){
      g.rect(x,y,length,1,ink)
    }
  }
  if(rise&&k>=8&&k<=12){
    // Reflet sur le bord extérieur de l'arc. Il s'éteint au freinage.
    const trail=[[41,39],[48,38],[54,35],[58,30],[59,24],[58,18],[55,12],[51,7],[44,4]]
    const end=[3,5,6,7,8][k-8]
    for(let i=end-3;i<end;i++)g.line(...trail[i],...trail[i+1],(k===12?[2,3,5]:[3,5,10])[i-end+3])
  }
  if(dive&&k>=2&&k<=5){
    // Reflets brefs sur la trajectoire qui précède le fer.
    const trail=[[10,13],[13,10],[17,8],[23,6],[31,6],[39,7],[46,10],[51,15],[54,21],[55,27]]
    const end=[0,0,3,5,7,9][k]
    for(let i=end-3;i<end;i++)g.line(...trail[i],...trail[i+1],[3,4,10][i-end+3])
  }
  leg(true);arm(true)
  {
    const flutter=airborne?[0,-1,-2,2,3,2,1,0,-2,-3,-4,-4,-3,0,2,0][phase]:cycle?round(between([0,1,2,1,0,-1,-2,-1],k)):0
    cel(fast?'foulard':'pan',b.x-(fast?23:15),b.y-7+flutter)
  }
  const armed=rise||hit||jump||dive||action==='Guard'
  if(!armed){
    const m=p.hammer
    link(b,m,2,7,9)
    cel('marteau',m.x-5,m.y-5)
  }
  // Le plastron accompagne la torsion autour de la ceinture.
  const twist=hit&&k>=2&&k<=7?[0,0,-1,-2,-1,2][k-2]:0
  cel('plastron',b.x+twist,b.y,false,0,10,14)
  leg(false)
  function profile(){
    cel('casque',h.x,h.y,false,0,11,11)
    cel('barbe',h.x,h.y,false,0,10,-7)
    // Reflet sur le bombé du casque pendant le creux de la respiration.
    if(action==='Guard'&&k>=9&&k<=14){
      const offset=k-9
      g.pixel(h.x-7+offset,h.y-7-Math.floor(offset/2),10)
    }
  }
  // L'arme et le gant suivent le même côté du buste. Une main qui
  // recule en X reste visible tant qu'elle est devant le visage en Z.
  const behind=armed&&p.hand.z<h.z
  if(!behind)profile()
  arm(false)
  if(armed){
    const w=p.hand,m=p.hammer
    const angle=Math.atan2(m.y-w.y,m.x-w.x)
    const tail=(hit||jump)&&k>=2&&k<=6?4:6
    const end={x:w.x-tail*Math.cos(angle),y:w.y-tail*Math.sin(angle)}
    link(end,m,1,7,9)
    // Élargir le fer au milieu du geste, sans déplacer le point de contact.
    const puissant=(hit&&k>=7&&k<=10)||(rise&&k>=8&&k<=10)||(dive&&k>=2&&k<=4)
    if(hit&&(k===7||k===8)){
      const x=round(m.x),y=round(m.y)
      g.line(x-12,y+4,x-8,y,9)
      g.line(x-8,y,x-4,y-2,10)
      g.line(x-9,y+6,x-5,y+2,5)
    }
    const axe=puissant?6:5
    const leve=rise&&k>=11&&k<=13
    if(leve)cel('ferLeve',m.x,m.y,false,angle*180/Math.PI+90,7,4)
    else cel(puissant?'masse':'fer',m.x,m.y,false,angle*180/Math.PI,axe,axe)
    cel(leve?'gantHaut':'poing',w.x-4,w.y-3)
    if(hit&&k===8)for(const [x,y] of [[-6,-6],[4,-9],[9,-3],[8,3]])g.line(m.x+x,m.y+y,m.x+1.3*x,m.y+1.3*y,10)
  }
  if(behind)profile()
  return p
}
module.exports=paint
