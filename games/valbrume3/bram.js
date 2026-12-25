// Costumes de Bram. Les pièces utilisent directement les indices des
// encres ST. Chaque pixel source mesure deux unités du squelette.
// Les points a et b indiquent l'attache et la direction de l'os.
function piece(a,b,lignes){
  const x1=Math.max(...lignes.map(l=>l.length)),y1=lignes.length
  const p={plein:(x,y)=>Boolean(lignes[y][x]?.trim()),indice:(x,y)=>parseInt(lignes[y][x],16)}
  return {x0:0,y0:0,x1,y1,a,b,k:2,p}
}
const tete=l=>piece([5,8],[5,0],l)
const barbe=l=>piece([3,1],[3,6],l)
const ecusson=l=>piece([2,2],[20,2],l)
const veste=l=>piece([4,7],[4,0],l)
const manche=l=>piece([2,1],[2,5],l)
const costumes={
  forge:{
    tete:tete([
      ' F   A    F',
      ' EF  FA  FE',
      '  E188881E',
      '  18ECC831',
      '  1AAA7AA1',
      '  14D1FF11',
      '  1497FF16',
      '   19996666',
      '   1499944']),
    barbe:barbe(['  9669',' 9AA499',' 499A94','  96A9','  4994','   94']),
    veste:veste(['  1DD1',' 1A99A1',' 4DDF941',' 49D79A1',' 14D9D4',' 111AA1','  4444']),
    manche:manche([' 7A','A991','4994',' 4D1',' 3C']),
    ecu:ecusson(['                     A','  8FEEE88888888888FFA9','  33388333A8333883331','   11111111111111111']),
    // Se grouper et rapprocher les poings des genoux sous la planche.
    milieu:{hips:[-3,7,0],lean:45,nod:25,hand:[11,10,4],backHand:[-11,6,-4],beard:14},
    entree:{hips:[-3,5,0],lean:33,nod:8,hand:[15,0,4],backHand:[-15,-4,-4],beard:-12}
  },
  givre:{
    tete:tete([
      'F   FFE',
      'EF  E8CF',
      'CEF18EFF81',
      ' 8EE88C883',
      '  8EC33C83',
      '   3CFFFFF',
      '   131FF11',
      '    C766666',
      '   38FF774']),
    barbe:barbe(['  FFFF',' FE88FF',' CEFE8E',' 8ECE8','  CFC','  E8']),
    veste:veste(['  EFE8','  8CCC3','  35E53','  35C51','  32321',' 31A712','  2323']),
    manche:manche([' EC','E8C3',' 35C',' 251',' 3F']),
    ecu:ecusson(['F                    F',' EECCCCCCCCCCCCCCCCFE','  883553338833355388','   2222222222222222']),
    // Une main à la carre, l'autre projetée en arrière.
    milieu:{hips:[-3,8,0],lean:37,nod:3,hand:[10,14,4],backHand:[-14,-8,-4],beard:18},
    entree:{hips:[-4,6,0],lean:51,nod:14,hand:[16,7,4],backHand:[-10,-9,-4],beard:-15}
  },
  braise:{
    tete:tete([
      ' FF',
      'FFFDDDD',
      ' E  4D99D',
      '   4DDDDDD',
      '  4DD9999D',
      '  FFFEEFFF',
      '  1381FF11',
      '   3C766666',
      '    9A7AA4']),
    barbe:barbe(['  AAAA',' A7699A',' 9AAA69','  9AA9','   A9']),
    veste:veste(['  A99A','  DA7D4',' 1DAD91',' 1DAD91',' 1D9D91',' 111A11','  4444']),
    manche:manche([' 9D','D994','49DD',' 4D4',' FF']),
    ecu:ecusson([' D                   F',' 9AA777AAA77777AAAAAA9','  4D4999D497D9994DD41','   11111111111111111']),
    // Ouvrir les bras au passage tête en bas.
    milieu:{hips:[-1,4,0],lean:12,nod:-9,hand:[15,-12,4],backHand:[-15,-10,-4],beard:-6},
    entree:{hips:[-2,5,0],lean:28,nod:9,hand:[16,0,4],backHand:[-15,-2,-4],beard:12}
  }
}
module.exports=costumes
