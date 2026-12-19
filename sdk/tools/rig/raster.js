// Tampon de profondeur par pixel. Les surfaces de profondeur égale sont
// départagées dans l'ordre de dessin. -1 reste transparent.
class Raster {
  constructor(w,h){
    this.w=w;this.h=h;this.z=0;this.clipped=0
    this.pixels=new Int8Array(w*h).fill(-1)
    this.depth=new Float64Array(w*h).fill(-Infinity)
  }
  layer(z){this.z=z;this.slope=null}
  // Projeter le centre de chaque pixel sur l'axe du membre. Les contours
  // et les reflets partagent ainsi exactement le même plan de profondeur.
  segment(a,b){
    const dx=b.x-a.x,dy=b.y-a.y,n=dx*dx+dy*dy
    if(!n||a.z===b.z){this.layer(Math.max(a.z,b.z));return}
    this.slope={x:a.x,y:a.y,dx:dx/n,dy:dy/n,start:a.z,end:b.z}
  }
  pixel(x,y,c){
    x=Math.round(x);y=Math.round(y)
    if(x<0||x>=this.w||y<0||y>=this.h){this.clipped++;return}
    const i=y*this.w+x
    let z=this.z
    const s=this.slope
    if(s){
      const t=(x-s.x)*s.dx+(y-s.y)*s.dy
      z=t<=0?s.start:t>=1?s.end:s.start+t*(s.end-s.start)
    }
    if(z>=this.depth[i]){this.pixels[i]=c;this.depth[i]=z}
  }
  rect(x,y,w,h,c){
    for(let i=0;i<Math.round(h);i++)for(let j=0;j<Math.round(w);j++)this.pixel(x+j,y+i,c)
  }
  line(x,y,u,v,c){
    const n=Math.max(1,Math.ceil(Math.max(Math.abs(x-u),Math.abs(y-v))))
    for(let i=0;i<=n;i++)this.pixel(x+(u-x)*i/n,y+(v-y)*i/n,c)
  }
  disc(x,y,r,c){
    for(let dy=-Math.floor(r);dy<=r;dy++){
      const dx=Math.floor(Math.sqrt(r*r-dy*dy))
      this.rect(x-dx,y+dy,dx*2+1,1,c)
    }
  }
  limb(a,b,r,c){
    const n=Math.max(1,Math.ceil(Math.hypot(b.x-a.x,b.y-a.y)))
    for(let j=0;j<=n;j++)this.disc(a.x+(b.x-a.x)*j/n,a.y+(b.y-a.y)*j/n,r,c)
  }
  poly(points,c){
    const rows=points.map(p=>p[1])
    for(let y=Math.ceil(Math.min(...rows));y<=Math.max(...rows);y++){
      const cross=[]
      points.forEach(([x1,y1],i)=>{
        const [x2,y2]=points[(i+1)%points.length]
        if((y1>y)!==(y2>y))cross.push(x1+(x2-x1)*(y-y1)/(y2-y1))
      })
      cross.sort((a,b)=>a-b)
      for(let i=0;i<cross.length;i+=2)
        for(let x=Math.ceil(cross[i]);x<=cross[i+1];x++)this.pixel(x,y,c)
    }
    points.forEach(([x,y],i)=>this.line(x,y,...points[(i+1)%points.length],c))
  }
  indexed(){return Array.from(this.pixels,v=>'.0123456789abcdef'[v+1]).join('')}
}
if(typeof module!=='undefined')module.exports=Raster
