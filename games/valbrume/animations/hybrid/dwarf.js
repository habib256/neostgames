const Skeleton=require('./skeleton')

// Les anciens tracés de membre avancent par division entière sur l'axe
// dominant. Respecter l'arrondi vers le bas, notamment au retour du bras.
function limb(g,a,b,r,c){
  const n=Math.max(Math.abs(a.x-b.x),Math.abs(a.y-b.y),1)
  for(let i=0;i<=n;i++){
    const x=a.x+Math.floor((b.x-a.x)*i/n),y=a.y+Math.floor((b.y-a.y)*i/n)
    for(let j=-r;j<=r;j++){
      const d=Math.floor(Math.sqrt(r*r-j*j))
      if(y+j<0||y+j>=g.h)continue
      for(let u=Math.max(0,x-d);u<=Math.min(g.w-1,x+d);u++)g.pixel(u,y+j,c)
    }
  }
}

module.exports=function(g,k,{meta}){
  const layers=meta.layers[k],bind={},parents={},motion={}
  const head=i=>meta.layers[i].find(a=>a[0]==='casque')?.[1]
  const dx=meta.starts[k]?0:Math.sign((head(k-1)-head(k))||0)
  const nodes=new Map()
  function pivot(x,y,z){
    const key=x+','+y
    if(!nodes.has(key)){
      const id='joint'+nodes.size
      nodes.set(key,id)
      bind[id]={x,y,z}
    }
    return nodes.get(key)
  }
  const pieces=layers.map(([name,x,y,z,skin,bone],i)=>{
    if(bone){
      const [u,v,r,c]=bone
      const start=pivot(u,v,z),end=pivot(x,y,z)
      // Les lignes successives d'un même os partagent ses articulations.
      if(start!==end&&Number(start.slice(5))<Number(end.slice(5)))parents[end]??=start
      return {start,end,r,c,z}
    }
    const id=bind[name]?name+i:name
    bind[id]={x,y,z}
    if(name==='barbe'){
      if(bind.casque)parents[id]='casque'
      bind[id+'Tip']={x,y:y+4,z}
      parents[id+'Tip']=id
      motion[id+'Tip']=[dx,0]
    }
    return {id,skin,name,z}
  })
  // Lier l'armure au pivot le plus proche de son point de fixation.
  for(const {id,name} of pieces)if(id&&!parents[id]&&nodes.size){
    const {x,y}=bind[id]
    const [u,v]={casque:[11,11],epaule:[6,4],fist:[3,3],grip:[2,2]}[name]||[0,0]
    const distance=j=>Math.hypot(bind[j].x-x-u,bind[j].y-y-v)
    parents[id]=[...nodes.values()].sort((a,b)=>distance(a)-distance(b))[0]
  }
  const rig=new Skeleton(bind,parents,motion)
  const p=rig.points
  for(const {id,skin,name,start,end,r,c,z} of pieces){
    if(start){
      g.layer(z)
      limb(g,p[start],p[end],r,c)
    }else if(name==='barbe'){
      g.layer(z)
      for(const [x,y,ink] of skin){
        const a=y<4?p[id]:p[id+'Tip']
        g.pixel(a.x+x,a.y+y-(y<4?0:4),ink)
      }
    }else rig.stamp(g,id,skin)
  }
  return p
}
