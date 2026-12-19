// Les longueurs et les positions sont exprimées en pixels ST. Le mouvement
// de la caméra n'est jamais inscrit dans les images de la banque.
const Dwarf = (() => {
  const model={width:2,depth:2,spine:10,neck:7,span:4,arm:[6.5,5.5],leg:[7,9],weapon:13,mount:[-5,-5,-6]}
  const palette=['000','101','112','223','345','567','210','421','632','753','776','710','121','241','452','673']
  function pose(x,y,lean,gx,gy,angle,beard,props={}){
    return {hips:[x,y,0],lean,nod:25,roll:0,turn:130,hand:[gx,gy,5],angle,pitch:0,
      backHand:[x+9.5,y-6,-3],foot:[36,40,2],backFoot:[20,40,-2],
      tilt:0,backTilt:0,elbow:6,backElbow:-12,knee:170,backKnee:190,beard,impact:0,stowed:0,ease:'flow',...props}
  }
  const guard={n:16,ticks:4,keys:{
    0:pose(28,31,9,36,28,-19,0),
    // Respiration lente. Une courte tenue au sommet évite le pompage.
    4:pose(28,32,9,36,29,-17,-1,{nod:26}),
    6:pose(28,32,9,35.6,29.7,-15,0,{nod:26}),
    10:pose(28,30,9,36,27,-22,1),
    12:pose(28,30,9,36,27,-22,1)
  }}
  // Du contact au tassement, passage sous le bassin puis poussée.
  // Une ligne par demi-foulée, échantillonnée toutes les deux images.
  const walk={n:32,ticks:2,keys:{}},run={n:32,ticks:2,keys:{}}
  const steps=[
    {clip:walk,travel:1,end:16,reach:37,
     height:[28.5,29.3,29.6,29,28,27,26.8,27.7],
     lean:[7,10,12,11,8,6,5,6],
     swing:[[20,37,18],[22,36,26],[25,36,22],[29,36,13],
            [34,35,-6],[37,35,-17],[38,37,-12]],
     // Trajectoire du poing par rapport à l'épaule. L'extrémité
     // du balancier ralentit, puis la main dépasse le bassin.
     fist:[[-8,6],[-9,6],[-8,7],[-6,9],[-2,11],[3,11],[7,8],[10,5],
           [11,3],[11,2],[10,4],[8,7],[4,10],[0,11],[-4,10],[-7,8]]},
    {clip:run,travel:2,end:10,reach:39,
     height:[28.5,29.8,30.2,29.4,28.3,27.7,26.5,27],
     lean:[21,26,29,28,24,20,17,18],
     swing:[[17,34,27],[16,31,56],[17,29,66],[21,32,56],[26,36,37],
            [31,36,13],[36,33,-6],[39,32,-14],[40,33,-18],[41,36,-13]],
     fist:[[-10,4],[-11,3],[-10,5],[-7,8],[-1,10],[6,9],[10,5],[11,0],
           [11,-2],[11,-3],[11,-2],[11,0],[10,5],[5,9],[-2,10],[-7,7]]}
  ]
  function boot(step,k,z){
    const t=k%32,shift=step.clip===run?z:0
    const [x,y,angle]=t<=step.end?[step.reach-t*step.travel,40,0]:step.swing[(t-step.end)/2-1]
    return [[x+shift,y,z],angle]
  }
  for(const step of steps)for(let k=0;k<32;k+=2){
    const fast=step.clip===run,i=k%16/2,y=step.height[i],lean=step.lean[i]
    const [foot,tilt]=boot(step,k,2),[backFoot,backTilt]=boot(step,k+16,-2)
    const rad=Math.PI/180,phase=k*Math.PI/16
    const turn=125+4*Math.cos(phase),roll=0
    const x=29,tx=x+10*Math.sin(lean*rad),ty=y-10*Math.cos(lean*rad)
    // Les deux bras partagent la même courbe, décalée d'un demi-cycle.
    function hand(far){
      const [u,v]=step.fist[(k/2+(far?8:0))%16]
      return [tx+(far?-1:1)*4*Math.cos(turn*rad)+u,ty+v,far?-4:5]
    }
    const [hx,hy]=hand(false)
    // Replier la jambe libre dans la profondeur lors du passage sous
    // le bassin. Sans ce degré de liberté, le genou rase le sol.
    function fold(t){
      return (fast?[8,12,15,30,46,54,49,38,38,50,59,40,22,12,8,6]:
        [8,10,12,15,17,26,39,48,54,56,50,38,23,12,8,7])[t%32/2]
    }
    step.clip.keys[k]=pose(x,y,lean,hx,hy,-128,
      (fast?-2:-.5)+1.4*Math.sin(2*phase-.9),{
        stowed:1,foot,backFoot,tilt,backTilt,nod:(fast?43:32)-lean,
        turn,roll,knee:180-fold(k),backKnee:180+fold(k+16),
        backHand:hand(true)})
  }
  function plant(c,travel,end){
    c.travel=travel;c.locked=true
    c.plants=['foot','backFoot'].map((id,i)=>{
      const start=i*16,[x,y,z]=c.keys[start][id]
      return {id,start,end:start+end,x,y,z}
    })
  }
  for(const step of steps)plant(step.clip,step.travel,step.end)
  // Armé, extension puis tassement. Les impacts coïncident avec les
  // quatre poses actives du marteau de la salle.
  const strike={n:16,ticks:4,durations:[4,4,4,5,5,5,8,2,2,1,6,4,3,4,4,4],keys:{
    0:{...guard.keys[0]},
    1:pose(27,32,10,35.5,29,-16,1),
    2:pose(26,33,6,32,26,-48,2),
    3:pose(25,32,0,29,20,-79,2,{elbow:40,turn:121}),
    4:pose(24,31,-7,24,17,-116,2,{elbow:78,turn:110}),
    5:pose(23,32,-11,18,16,-143,2,{elbow:155,turn:100}),
    6:pose(23,33,-12,16,17,-145,1,{elbow:175,turn:98}),
    7:pose(27,30,1,26,17,-109,-1,{elbow:80,turn:105}),
    8:pose(30,31,10,38,18,-32,-2,{turn:138,elbow:75}),
    9:pose(32,33,19,42,25,-17,-3,{turn:143,elbow:74,pitch:36}),
    10:pose(33,35,23,42,32,22,-1,{turn:141,elbow:77,pitch:34,impact:1,nod:36}),
    11:pose(33,36,24,41,34,22,2,{turn:140,elbow:76,pitch:34,nod:37}),
    12:pose(32,34,21,41,33,21,3,{nod:37}),
    13:pose(30,32,16,39,30,10,2,{nod:34}),
    14:pose(29,31,12,36,27,-13,1),
    15:pose(28,30.6,10,35,27,-24,0)
  }}
  const clips={'Guard':guard,'Walk':walk,'Run':run,'Charged smash':strike}
  return {model,clips,palette,name:'Iron Dwarf'}
})()
if(typeof module!=='undefined')module.exports=Dwarf
