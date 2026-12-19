// Vol, anticipation, morsure, recul et plongée dans les Mines.
// Les extrémités suivent les coudes avec un retard d'une phase.
const face=[
  '00...........00','050.........050','05300.....00350','043b0000000b340',
  '.0bc4566545cb0.','.0234433344320.','..03000200030..',
  '..007e000e700..','..006e0b0e600..','..0cb0cdc0bc0..',
  '...0bb000bb0...','....0600060....','.....60f06.....','......000......']
module.exports=function fly(g,k){
  const [y,elbow,tip,reach]=[[19,-9,0,20],[17,-7,-10,20],[16,2,-1,21],[18,4,12,16],
    [13,-8,-5,18],[25,-14,-7,21],[19,4,13,17],[30,-17,-10,21]][k]
  const points={chest:{x:24,y:y+4,z:0}}
  for(const s of [-1,1]){
    const side=s<0?'left':'right',z=s<0?-3:-2
    const a=points[side+'Shoulder']={x:24+s*4,y:y+2,z}
    const e=points[side+'Elbow']={x:24+s*12,y:y+elbow,z}
    const b=points[side+'Tip']={x:24+s*reach,y:y+tip,z}
    a.parent='chest'
    e.parent=side+'Shoulder'
    b.parent=side+'Elbow'
    const xy=p=>[p.x,p.y]
    g.layer(z)
    const ribs=[xy(b),[24+s*(reach-4),y+tip+3],[24+s*9,y+8],[24+s*5,y+7]]
    for(let i=1;i<ribs.length;i++){
      const l=ribs[i-1],r=ribs[i]
      g.poly([xy(e),l,[(l[0]+r[0])/2,(l[1]+r[1])/2-2],r],i===1?10:2)
      g.line(e.x,e.y,...r,11)
      g.line(e.x,e.y,e.x+(r[0]-e.x)*.55,e.y+(r[1]-e.y)*.55,12)
    }
    g.poly([xy(a),xy(e),ribs[3]],3)
    for(const [u,v] of [[a,e],[e,b]]){
      g.limb(u,v,2,0);g.limb(u,v,1,11)
      g.line(u.x,u.y-1,v.x,v.y-1,13)
    }
    g.disc(e.x,e.y,1,14)
  }
  g.layer(0);g.disc(24,y+4,7,0);g.disc(24,y+4,6,2);g.disc(23,y+4,5,3)
  points.head={x:24,y,z:1,parent:"chest"}
  g.layer(1)
  face.forEach((row,j)=>[...row].forEach((v,i)=>{if(v!=='.')g.pixel(points.head.x-7+i,points.head.y-8+j,parseInt(v,16))}))
  return points
}
