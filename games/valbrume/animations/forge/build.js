// Le fichier autonome et le compilateur de banques partagent le même moteur.
const fs=require('node:fs'),path=require('node:path')
const sdk=path.resolve(__dirname,'../../../../sdk/tools/rig')
const out=path.resolve(__dirname,'../../out')
fs.mkdirSync(out,{recursive:true})
const read=file=>fs.readFileSync(file,'utf8')
const files=['engine.js','raster.js','dwarf.js','art.js','workbench.js']
const kit=JSON.parse(read(path.join(__dirname,'kit.json')))
const script='const DwarfKit='+JSON.stringify(kit)+';\n'+files.map(f=>read(path.join(['dwarf.js','art.js'].includes(f)?__dirname:sdk,f))).join('\n;\n')
const html=read(path.join(sdk,'workbench.html')).replace('/*PROGRAM*/',()=>script+'\nworkbench(Dwarf,DwarfArt)')
fs.writeFileSync(path.join(out,'Forge.html'),html)
