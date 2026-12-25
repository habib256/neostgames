// Le masque ST vaut 1 là où le fond est conservé. Ne jamais le déduire
// des couleurs RVB, ni du OU des plans (l'encre zéro peut être opaque).
const Sprite = (() => {
  function analyse(pixels,w,h,mirror=false){
    const cols=w/16+1,groups=cols*h
    const ink=new Uint16Array(groups)
    let left=w,right=0,top=h,bottom=0,visible=0
    for(let i=0;i<pixels.length;i++){
      if(pixels[i]==='.')continue
      const x=mirror?w-1-i%w:i%w,y=Math.floor(i/w)
      ink[y*cols+(x>>4)]|=0x8000>>(x&15)
      left=Math.min(x,left);right=Math.max(x+1,right)
      top=Math.min(y,top);bottom=Math.max(y+1,bottom);visible++
    }
    const bounds=visible?[left,top,right-left,bottom-top]:[0,0,0,0]
    // Un groupe de débordement à droite, même pour la phase zéro.
    const phases=Array.from({length:16},(_,shift)=>{
      const masks=new Uint16Array(groups)
      let empty=0,opaque=0
      for(let j=0;j<groups;j++){
        const prev=j%cols?ink[j-1]:0
        masks[j]=~((prev<<16|ink[j])>>>shift)
        if(masks[j]===65535)empty++
        if(masks[j]===0)opaque++
      }
      const sparse=2+2*Math.ceil(groups/16)+10*(groups-empty)
      return {masks,empty,mixed:groups-empty-opaque,opaque,sparse}
    })
    return {visible,bounds,cols,phases,masked:groups*10}
  }

  // Canvas.toDataURL produit une image RVBA qui perd les indices. Créer
  // à la place une planche indexée avec la transparence après les encres.
  const u32=n=>new Uint8Array([n>>>24,n>>>16,n>>>8,n])
  function chunk(name,data){
    const bytes=new Uint8Array(4+data.length)
    bytes.set(new TextEncoder().encode(name))
    bytes.set(data,4)
    let crc=-1
    for(const byte of bytes){
      crc^=byte
      for(let i=0;i<8;i++)crc=(crc>>>1)^((crc&1)?0xedb88320:0)
    }
    return [u32(data.length),bytes,u32(~crc)]
  }
  async function png({w,h,palette},frames){
    const width=w*frames.length
    const raw=new Uint8Array((1+width)*h)
    frames.forEach((pixels,k)=>{
      for(let y=0;y<h;y++)for(let x=0;x<w;x++){
        const v=pixels[y*w+x]
        raw[y*(1+width)+1+w*k+x]=v==='.'?palette.length:parseInt(v,16)
      }
    })
    const rgb=palette.flatMap(color=>color.slice(1).match(/../g).map(v=>parseInt(v,16)))
    const stream=new Blob([raw]).stream().pipeThrough(new CompressionStream('deflate'))
    const packed=new Uint8Array(await new Response(stream).arrayBuffer())
    return new Blob([new Uint8Array([137,80,78,71,13,10,26,10]),
      ...chunk('IHDR',[...u32(width),...u32(h),8,3,0,0,0]),
      ...chunk('PLTE',[...rgb,0,0,0]),
      ...chunk('tRNS',[...palette.map(()=>255),0]),
      ...chunk('IDAT',packed),...chunk('IEND',[])],{type:'image/png'})
  }
  return {analyse,png}
})()
if(typeof module!=='undefined')module.exports=Sprite
