// Les clés donnent les pivots de référence dans le repère du personnage.
// Chaque correction locale se propage aux enfants, jamais aux autres branches.
class Skeleton {
  constructor(bind,parents={},motion={}){
    this.bind=bind
    this.points={}
    const active=new Set()
    const solve=name=>{
      if(this.points[name])return this.points[name]
      if(active.has(name))throw Error('Cyclic bone '+name)
      active.add(name)
      const ref=bind[name],parent=parents[name]
      const a=parent?solve(parent):null
      const [dx=0,dy=0,dz=0]=motion[name]||[]
      const point={x:ref.x+dx,y:ref.y+dy,z:ref.z+dz}
      if(a){
        for(const axis of ['x','y','z'])point[axis]+=a[axis]-bind[parent][axis]
        point.parent=parent
      }
      active.delete(name)
      return this.points[name]=point
    }
    for(const name of Object.keys(bind))solve(name)
  }
  // Un point de texture suit son os. Un segment reliant deux os suit
  // les deux articulations et reste continu quand elles se séparent.
  strokes(name,skin,plot){
    const p=this.points[name],ref=this.bind[name]
    const end=(u,v)=>{
      const key=Object.keys(this.bind).find(id=>{
        const q=this.bind[id]
        return q.x===ref.x+u&&q.y===ref.y+v
      })
      return key?this.points[key]:{x:p.x+u,y:p.y+v}
    }
    for(const row of skin){
      if(row.length===3){plot(p.x+row[0],p.y+row[1],row[2]);continue}
      const [x,y,u,v,r,c]=row,a=end(x,y),b=end(u,v)
      const n=Math.max(Math.abs(a.x-b.x),Math.abs(a.y-b.y),1)
      for(let i=0;i<=n;i++){
        const cx=a.x+Math.floor((b.x-a.x)*i/n),cy=a.y+Math.floor((b.y-a.y)*i/n)
        for(let j=-r;j<=r;j++){
          const d=Math.floor(Math.sqrt(r*r-j*j))
          for(let k=-d;k<=d;k++)plot(cx+k,cy+j,c)
        }
      }
    }
  }
  // Motifs en coordonnées locales. Le miroir et la rotation de chute
  // interviennent après la résolution des articulations.
  stamp(g,name,skin,project=(x,y)=>[x,y],shade=null){
    const p=this.points[name]
    g.layer(p.z)
    for(const [u,v,c] of skin){
      const [x,y]=project(p.x+u,p.y+v)
      g.pixel(x,y,shade?shade(c,u,v):c)
    }
  }
}
module.exports=Skeleton
