module.exports=function(g,k){
  const x=k<4?18:16,y=8,core={x,y,z:1}
  g.layer(0)
  if(k<4){
    for(let j=0;j<7;j++){
      g.line(2+(k*5+j*3)%10,2+j*2,19,2+j*2,15)
      g.line(11+(k+j)%5,2+j*2,19,2+j*2,5)
    }
    const a=k<2?4:6
    g.layer(1)
    g.disc(x,y,a,15);g.disc(x,y,a-1,5);g.disc(x+1,y,a-2,10)
    for(let j=0;j<6;j++){
      const angle=(j+k*.28)*Math.PI/3
      g.pixel(x+(a+2)*Math.cos(angle),y+(a+1)*Math.sin(angle),10)
    }
  }else{
    const a=k-4
    for(let j=0;j<12;j++){
      const angle=j*Math.PI/6,u=Math.cos(angle),v=Math.sin(angle)
      const px=x+Math.round((6+2*a)*u),py=y+Math.round((4+a)*v)
      g.line(px,py,px+Math.round(2*u),py,j%2?15:10)
    }
    g.layer(1)
    if(a<3)g.disc(x,y,6-a*2,10)
  }
  return {core}
}
