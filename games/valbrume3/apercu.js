// Planche de comparaison hors disquette. Même masque, mêmes os et mêmes
// 24 caps que la banque ST. Aucun rééchantillonnage entre deux poses.
const fs=require('fs'),{execFileSync}=require('child_process'),os=require('os'),path=require('path')
const W=480,H=208,P=40,N=24
const noms=Object.keys(require('./bram.js'))
const couleurs=['ffbf55','88efff','ff8c77']
function paysage(){
  const font=fs.readFileSync('out/police.bin')
  const sommets=fs.readFileSync('out/sommets.ppm').subarray(-320*188*3)
  const b=Buffer.alloc(W*H*3)
  const point=(x,y,c)=>b.writeUIntBE(parseInt(c,16),(x+y*W)*3,3)
  function bloc(x,y,w,h,c){for(let j=y;j<y+h;j++)for(let i=x;i<x+w;i++)point(i,j,c)}
  function titre(s,x,y,t,c){
    for(const a of s){
      for(let j=0;j<7;j++)for(let i=0;i<5;i++)
        if(font[(a.charCodeAt(0)-32)*8+j]&(64>>i))bloc(x+i*t,y+j*t,t,t,c)
      x+=7*t
    }
  }
  const nuit=['10132d','141838','181f46','1e2852','283664','334476','40548c','4d659f','6075ac','7887bd','9b98c4','bda6c3','d8b8c5']
  for(let y=0;y<165;y++)bloc(0,y,W,1,nuit[Math.min(nuit.length-1,Math.floor(y/11))])
  for(let i=0;i<93;i++){
    const x=(i*173+5)%476+2,y=26+(i*79+i*i*81)%93
    point(x,y,i%3?'7386af':'dbe8ff')
    if(i%13===0){bloc(x-1,y,3,1,'bad4ea');bloc(x,y-1,1,3,'bad4ea');point(x,y,'ffffff')}
  }
  for(let y=114;y<165;y++)for(let x=0;x<W;x++){
    const i=3*((y-84)*320+x%320)
    if(sommets[i]===144)continue
    for(let k=0;k<3;k++)b[3*(y*W+x)+k]=sommets[i+k]*.53+[11,18,40][k]
  }
  bloc(0,165,W,H-165,'10132d')
  bloc(0,165,W,1,'53648a')
  titre('VALBRUME III',12,9,1,'f3f5ff')
  titre('BRAM',W-38,9,1,'f9c362')
  for(let j=0;j<3;j++){
    const x=80+160*j,c=couleurs[j]
    if(j)bloc(x-80,29,1,166,'34456e')
    // Quatre mires fines indiquent l'axe sans cacher le personnage.
    for(const d of [-1,1]){
      bloc(x-2,89+67*d,4,6,'161834')
      bloc(x-1,90+67*d,2,4,c)
      bloc(x+d*65-2,91,4,2,c)
    }
    const nom=noms[j].toUpperCase(),u=x-(nom.length*7+14)
    bloc(u,176,19,19,c)
    titre('ABC'[j],u+5,178,2,'11132e')
    titre(nom,u+26,178,2,'e6eeff')
  }
  return b
}
// Les trois poses montées sur une pente par animal. Reprendre le panorama,
// la police et les six phases du jeu. Une foulée dure 24 pas de 20 ms.
function defile(geant,RVB,ecrit,magick){
  const w=320,h=118,centres=[51,160,266]
  const noms=['POLAR BEAR','FROST DRAGON','SNOW HARE']
  const sommets=fs.readFileSync('out/sommets.ppm').subarray(-320*188*3)
  const font=fs.readFileSync('out/police.bin')
  const fond=Buffer.alloc(w*h*3)
  const point=(b,x,y,c)=>b.set(c,(y*w+x)*3)
  const sol=x=>78+Math.round(4.3*Math.sin((x-52)*6*Math.PI/w))
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){
    const d=y-sol(x),i=3*(Math.min(187,y+9)*w+x)
    const ciel=sommets[i]===144&&sommets[i+1]===216&&sommets[i+2]===252
    const c=d>=0?RVB[d<2?15:d<7?14:d<17?12:8]:
      ciel?[55+3*y,94+2*y,197+y]:sommets.subarray(i,i+3)
    point(fond,x,y,y<100?c:[29,18,53])
  }
  noms.forEach((nom,j)=>{
    for(let k=0;k<nom.length;k++)for(let y=0;y<7;y++)for(let x=0;x<5;x++)
      if(font[(nom.charCodeAt(k)-32)*8+y]&(64>>x))
        point(fond,centres[j]-nom.length*3+6*k+x,105+y,j===1?RVB[10]:RVB[15])
  })
  const frames=[]
  for(let k=0;k<24;k++){
    const b=Buffer.from(fond),t=k*Math.PI/12
    for(let i=0;i<32;i++){
      const x=(i*10+(i%4)*3+320-k*5)%320,y=sol(x)+4+(i%4)*3
      for(let j=0;j<4;j++)if(x+j<w)point(b,x+j,y,RVB[15])
    }
    const pose=(nom,j,hauteur,angle)=>{
      const m=geant(nom,k%6,angle),cx=centres[j],cy=sol(cx)-Math.round(hauteur)
      const r=Math.round(20-hauteur*.32)
      for(let u=-r;u<=r;u++)for(let v=0;v<(Math.abs(u)<r*.7?3:2);v++)
        point(b,cx+u,sol(cx+u)+v,RVB[12])
      m.l.forEach((c,i)=>{
        if(c>=0)point(b,cx+i%m.w-48,cy+Math.floor(i/m.w)-m.oy,RVB[c])
      })
    }
    pose('Ours',0,0,14)
    pose('Dragon',1,21+7*Math.sin(t),Math.abs(Math.cos(t))<.55?0:Math.cos(t)>0?-9:9)
    const p=(k%12)/12
    pose('Lievre',2,64*p*(1-p),p<.42&&p>0?-8:p>.7?30:14)
    frames.push(ecrit('geants'+k,b,w,h))
  }
  magick('-delay','8',...frames,'-sample','300%','-loop','0','-layers','OptimizeFrame','out/geants.gif')
}
module.exports=function({costumes,salto,geant,RVB,OX,OY}){
  const dossier=fs.mkdtempSync(path.join(os.tmpdir(),'bram-'))
  const ecrit=(nom,b,w,h)=>{
    const f=path.join(dossier,nom+'.ppm')
    fs.writeFileSync(f,Buffer.concat([Buffer.from(`P6\n${w} ${h}\n255\n`),b]))
    return f
  }
  const magick=(...args)=>execFileSync('magick',args,{timeout:90000})
  const fond=paysage()
  const photos=Array.from({length:N},()=>Buffer.from(fond))
  const cx=OX-P/2,cy=OY-P/2
  const osUtiles='head torso shoulder elbow hand backShoulder backElbow backHand hips hip knee foot backHip backKnee backFoot'.split(' ')
  const trajectoires=[]
  try{
    defile(geant,RVB,ecrit,magick)
    for(const [j,nom] of noms.entries()){
      const feuille=Buffer.alloc(6*P*4*P*4)
      const os=[]
      let rayon=0
      for(let k=0;k<N;k++){
        const m=salto(k,costumes[nom])
        os.push(osUtiles.map(id=>m.os[id].map((a,i)=>Math.round((a-(i?cy:cx))*100)/100)))
        let aire=0,xm=0,ym=0
        m.l.forEach((c,a)=>{
          if(c<0)return
          const x=a%m.w-cx,y=Math.floor(a/m.w)-cy
          if(x<0||y<0||x>=P||y>=P)throw Error('Pose outside preview')
          aire++;xm+=x+.5-P/2;ym+=y+.5-P/2
          feuille.set([...RVB[c],255],4*((Math.floor(k/6)*P+y)*6*P+k%6*P+x))
          for(let v=0;v<4;v++)for(let u=0;u<4;u++)
            photos[k].set(RVB[c],3*((12+y*4+v)*W+j*160+x*4+u))
        })
        rayon=Math.max(rayon,Math.hypot(xm,ym)/aire)
      }
      console.log(nom+' • max silhouette offset '+rayon.toFixed(2)+' px')
      if(!(rayon<2))throw Error('Unstable spin centre')
      trajectoires.push(os)
      const f=path.join(dossier,nom+'.rgba')
      fs.writeFileSync(f,feuille)
      magick('-size','240x160','-depth','8',f,'out/bram-'+nom+'.png')
    }
    const frames=photos.map((b,k)=>ecrit('pose'+k,b,W,H))
    magick(frames[0],'-sample','200%','out/bram.png')
    magick('-delay','8',...frames,'-sample','200%','-loop','0','-layers','OptimizeFrame','out/bram.gif')
    magick('-delay','8',...frames,'-crop','160x180+160+20','+repage','-sample','200%','-loop','0','-layers','OptimizeFrame','out/bram-givre.gif')
    const png=path.join(dossier,'fond.png')
    magick(ecrit('fond',fond,W,H),png)
    const images=[png,...noms.map(n=>'out/bram-'+n+'.png')].map(f=>fs.readFileSync(f).toString('base64'))
    const modele=fs.readFileSync('bram.html','utf8')
    fs.writeFileSync('out/bram.html',modele.replace('/*POSES*/',JSON.stringify({images,os:trajectoires})))
  }finally{fs.rmSync(dossier,{recursive:true,force:true})}
}
