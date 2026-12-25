# Atlas facultatif après compilation. Les illustrations proviennent
# des données assemblées pour le jeu. Aucun fichier ajouté à la disquette.
require 'zlib'
require 'base64'
require 'json'
require_relative 'paysages'
Dir.chdir(__dir__)

# Recomposer les quatre plans du ST et le ciel tel qu'il apparaît sans la piste.
def bloc(type,data)
  [data.bytesize].pack('N')+type+data+[Zlib.crc32(type+data)].pack('N')
end
def png(nom,palette,heure)
  mots=File.binread("out/lumieres.bin",64,(palette*48+heure)*64).unpack('n*')
  couleurs=mots.map{|n| [8,4,0].map{|k|((n>>k)&7)*34}.pack('C*')}.join
  indices=File.binread("out/#{nom}.bin").unpack('n*').each_slice(4).flat_map{|a,b,c,d|
    15.downto(0).map{|i| a[i]+b[i]*2+c[i]*4+d[i]*8 }
  }
  pixels=Array.new(30*320,0)+indices
  raise "Invalid panorama size for #{nom}" unless pixels.size==188*320
  trame=pixels.each_slice(320).with_index.map do |ligne,y|
    sky=[(y+12)/7,15].min+16
    [0,*ligne.map{|v|v==0 ? sky : v}].pack('C*')
  end.join
  entete=[320,188,8,3,0,0,0].pack('N2C5')
  data="\x89PNG\r\n\x1a\n".b+bloc('IHDR',entete)+bloc('PLTE',couleurs)+bloc('IDAT',Zlib.deflate(trame,9))+bloc('IEND','')
  Base64.strict_encode64(data)
end
# Utiliser les mêmes noms que le sélecteur, en développant les libellés courts.
titres={'sommets'=>'Snow peaks','lac'=>'Alpine lake','melezes'=>'Larch valley',
        'delta'=>'Braided river','col'=>'Sea of clouds','aiguilles'=>'Granite spires','basalte'=>'Basalt cliffs'}
noms=PAYSAGES.map{|nom,menu,*|titres.fetch(nom,menu.capitalize)}
# Une vue au départ et à mi-pente a deux éclairages. Partager la même
# image pour toutes les descentes qui la présentent au même moment.
art={}
ITINERAIRES.each do |route|
  route.each_with_index do |i,k|
    nom,_,pal=PAYSAGES[i]
    art["#{i}/#{k}"] ||= png(nom,pal,[2,34,47][k])
  end
end
html=DATA.read.sub('__DATA__'){[ITINERAIRES,noms,art].to_json}
html.sub!('__COUNT__',"#{ITINERAIRES.size} descents · #{PAYSAGES.size} landscapes")
File.write('out/atlas.html',html)
puts "Atlas, #{art.size} plates, #{html.bytesize} bytes"

__END__
<!doctype html>
<html lang="en">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Valbrume III · Mountain atlas</title>
<style>
*{box-sizing:border-box}
body{margin:0;background:#f3f8fc;color:#122f4d;font:16px/1.35 -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif}
main{width:min(94%,1060px);margin:0 auto;padding:clamp(12px,3vh,36px) 0}
header,nav,footer,.setting{display:flex;align-items:center;justify-content:space-between;gap:8px}
header{margin-bottom:16px;flex-wrap:wrap}
.brand{font-size:12px;letter-spacing:2px;text-transform:uppercase;font-weight:bold;color:#276797}
h1{margin:1px 0 0;font:normal clamp(27px,4vw,36px)/1.15 Georgia,serif;letter-spacing:-.7px}
button,select{cursor:pointer;background:white;font:inherit;color:inherit;border:1px solid #c1d6e5;border-radius:6px;min-height:44px}
nav button{width:44px;font-size:23px}
select{max-width:51vw;padding:0 12px;font-weight:600}
button:focus-visible,select:focus-visible{outline:3px solid #bb501f;outline-offset:3px}
button:hover,select:hover{border-color:#276797}
.hero{margin:0;background:#cee;border-radius:4px;overflow:hidden}
img{image-rendering:pixelated;display:block;width:100%;aspect-ratio:320/188}
.steps{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:clamp(6px,2vw,20px);margin:16px 0}
.steps button{border:2px solid transparent;text-align:left;padding:5px;border-radius:6px;background:none}
.steps button[aria-pressed=true]{border-color:#215680;background:#fff}
.steps button:hover{background:#e2eef7}
.steps img{aspect-ratio:4;object-fit:cover;object-position:center 46%}
.setting{padding:9px 3px 4px;flex-wrap:wrap;font-size:clamp(13px,1.9vw,17px)}
time{font-size:13px;font-variant-numeric:tabular-nums;color:#376080}
footer{border-top:1px solid #cfdfec;padding-top:12px;font-size:13px;color:#436482;flex-wrap:wrap}
@media(min-width:850px) and (max-height:940px){main{width:min(94%,110vh)}.steps{margin:10px 0}.steps img{aspect-ratio:5}}
@media(max-width:620px){nav{width:100%}select{max-width:none;flex:1}.steps img{aspect-ratio:2.1}.steps{align-items:stretch}.setting{display:grid;gap:0;padding:5px 0}.steps button{display:flex;flex-direction:column}.setting b{min-height:35px}}
</style>
<main>
<header>
<div><div class="brand">Valbrume III</div><h1>Mountain atlas</h1></div>
<nav aria-label="Route">
<button aria-label="Previous level" id="prev">←</button>
<select aria-label="Starting level" id="level"></select>
<button aria-label="Next level" id="next">→</button>
</nav>
</header>
<figure class="hero" aria-live="polite"><img id="panorama" alt=""></figure>
<section class="steps" aria-label="Panoramas along the route">
<button><img alt=""><span class="setting"><b></b><time>0:00</time></span></button>
<button><img alt=""><span class="setting"><b></b><time>0:48</time></span></button>
<button><img alt=""><span class="setting"><b></b><time>1:36</time></span></button>
</section>
<footer><span>__COUNT__ · Atari ST</span><span>← → &nbsp; Level &nbsp; · &nbsp; 1 2 3 &nbsp; View</span></footer>
</main>
<script>
const [routes,names,images]=__DATA__;
const level=document.querySelector('#level'),panorama=document.querySelector('#panorama');
const buttons=[...document.querySelectorAll('.steps button')];
let index=0, step=0;
function show(i,s){
  index=(i+routes.length)%routes.length;
  step=s;
  level.selectedIndex=index;
  buttons.forEach((button,k)=>{
    const id=routes[index][k];
    const src='data:image/png;base64,'+images[id+'/'+k];
    button.setAttribute('aria-pressed',String(k===s));
    button.querySelector('img').src=src;
    button.querySelector('b').textContent=names[id];
    if(k===s){panorama.src=src;panorama.alt=names[id];}
  });
}
routes.forEach(([a],i)=>level.add(new Option('Level '+String(i+1).padStart(2,'0')+' · '+names[a],i)));
buttons.forEach((b,k)=>b.onclick=()=>show(index,k));
level.onchange=()=>show(level.selectedIndex,step);
document.querySelector('#prev').onclick=()=>show(index-1,step);
document.querySelector('#next').onclick=()=>show(index+1,step);
document.addEventListener('keydown',e=>{
  if(e.target===level||e.altKey||e.ctrlKey||e.metaKey)return;
  if(e.key==='ArrowRight')show(index+1,step);
  if(e.key==='ArrowLeft')show(index-1,step);
  if(/^[123]$/.test(e.key))show(index,Number(e.key)-1);
});
show(0,0);
</script>
</html>
