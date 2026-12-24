# Trois airs originaux pour la traversée, la côte et les mines, à deux
# voix : mélodie sur B, accompagnement pincé sur A. Une frappe légère
# marque la mesure à terre sur C. Un top dure 40 ms, une image du jeu.
# Notation : NOTE:croches, r = silence. Une croche compte `croche` tops.
Dir.chdir(__dir__)
Dir.mkdir('out') unless Dir.exist?('out')
module Musique
  DEMI={'C'=>0,'D'=>2,'E'=>4,'F'=>5,'G'=>7,'A'=>9,'B'=>11}
  BASE=32                      # la note 1 du jeu vaut 33 en MIDI
  ACCORDS={'Dm'=>[38,45,53],'Bb'=>[34,41,50],'C'=>[36,43,52],'F'=>[41,48,57],
           'Gm'=>[43,50,58],'A'=>[33,40,49],'Am'=>[33,40,48],'G'=>[43,50,59],
           'Em'=>[40,47,55],'D'=>[38,45,54],'Bm'=>[35,42,50]}
  # Chanson de marin à 6/8. L'accompagnement balance comme la houle.
  MER={croche:5,mesure:6,ordre:'AABA',motif:[[0,2],[2,1],[1,2],[2,1]],frappe:nil,
    'A'=>['Dm Dm C C Bb F Gm A',
      'D5:2 E5 F5:2 G5 | A5:4 F5 A5 | G5:2 E5 C5:2 E5 | G5:3 E5:3 |
       F5:2 D5 Bb4:2 D5 | F5:2 A5 C6:3 | Bb5:2 A5 G5:2 F5 | E5:3 C#5:3'],
    'B'=>['F C Dm Am Bb F C Dm',
      'A5:3 C6:2 A5 | G5:3 E5:3 | F5:2 G5 A5:2 D6 | C6:3 A5:3 |
       Bb5:2 D6 Bb5:2 A5 | A5:2 G5 F5:3 | G5:2 F5 E5:2 C5 | D5:5 r']}
  # Marche claire et sautillante, en sol.
  COTE={croche:6,mesure:8,ordre:'AABA',motif:[[0,2],[2,1],[1,1],[0,2],[2,2]],
    frappe:[[0,2],[1,2],[0,2],[1,1],[1,1]],
    'A'=>['G C Em D G C D G',
      'B4 D5 G5:2 F#5 G5 A5:2 | G5 E5 C5:2 E5:4 | G5 F#5 E5:2 B4 E5 F#5:2 | A5:3 F#5 D5:4 |
       B5:2 A5 G5 D5:2 G5:2 | E5 G5 C6:2 B5 A5 G5:2 | A5:2 C6 B5 A5 G5 F#5:2 | G5:6 r:2'],
    'B'=>['Em Bm C G Am Em C D',
      'E5:2 G5:2 B5:3 A5 | F#5:3 D5 B4:4 | C5 E5 G5:2 E5 G5 C6:2 | B5:3 A5 G5:4 |
       A5:2 E5:2 C6:3 B5 | G5:3 F#5 E5:4 | E5 F#5 G5 A5 G5:2 E5:2 | F#5:2 A5:2 D5:4']}
  # Pas lourd des forges. La partie B reprend l'appel de « La porte
  # d'ambre », la ballade du premier Valbrume : c'est Eira qu'on cherche.
  MINES={croche:7,mesure:8,ordre:'AABA',motif:[[0,3],[1,1],[2,2],[1,2]],
    frappe:[[2,4],[1,2],[1,2]],
    'A'=>['Dm Bb C A Dm Gm A Dm',
      'D5:3 F5 E5:2 D5:2 | Bb4:4 D5:4 | C5:3 E5 D5:2 C5:2 | A4:6 r:2 |
       D5:2 E5:2 F5:2 A5:2 | G5:3 F5 D5:4 | C#5:2 E5:2 G5:2 E5:2 | D5:6 r:2'],
    'B'=>['Dm Bb C Dm F C Gm A',
      'D5 F5 A5:3 G5 F5:2 | D5 Bb4 A4:2 G4 A4 Bb4:2 | C5 E5 G5:2 C6 B5 G5:2 | A5 F5 D5:4 C5 D5 |
       F5 A5 C6:3 A5 F5:2 | E5 G5 C6 B5 G5:2 E5:2 | D5 Bb4 G4:2 Bb4:2 D5:2 | C#5:2 E5:2 A4:4']}

  def self.midi(nom)
    return 0 if nom=='r'
    n,alteration,octave=nom.match(/\A([A-G])([#b]?)(\d)\z/).captures
    12*(octave.to_i+1)+DEMI.fetch(n)+{''=>0,'#'=>1,'b'=>-1}[alteration]
  end

  # Mélodie et accompagnement d'une partie, en paires [note, tops].
  def self.partie(air,lettre)
    accords,chant=air.fetch(lettre)
    accords=accords.split
    mesures=chant.split('|').map{|m|m.split.map{|n|nom,duree=n.split(':');[midi(nom),(duree||1).to_i]}}
    raise "#{lettre}: #{mesures.size} mesures" unless mesures.size==accords.size
    mesures.each_with_index{|m,i|raise "#{lettre}, mesure #{i+1}" unless m.sum(&:last)==air[:mesure]}
    raise 'motif' unless air[:motif].sum(&:last)==air[:mesure]
    basse=accords.flat_map{|a|air[:motif].map{|degre,duree|[ACCORDS.fetch(a)[degre],duree]}}
    [mesures.flatten(1),basse].map{|v|v.map{|n,d|[n,d*air[:croche]]}}
  end

  def self.voix(air)=air[:ordre].chars.map{|l|partie(air,l)}.transpose.map{|v|v.flatten(1)}
  def self.frappe(air)=(air[:frappe]||[[0,air[:mesure]]]).map{|n,d|[n,d*air[:croche]]}
  def self.periode(midi)=(125000/(440*2**((midi-69)/12.0))).round
end

if __FILE__==$0
  octets=lambda{|suite|"    dc.b #{suite.flatten.join(',')}\n"}
  notes=[]
  sortie=+"; Produit par musique.rb. Paires note et durée, fermées par deux zéros.\n"
  table=[]
  {'Mer'=>Musique::MER,'Cote'=>Musique::COTE,'Mines'=>Musique::MINES}.each do |nom,air|
    chant,basse=Musique.voix(air)
    raise "#{nom}: voix décalées" unless chant.sum(&:last)==basse.sum(&:last)
    depart=air[:ordre].index('B')
    avant=air[:ordre][0,depart].chars.map{|l|Musique.partie(air,l)}
    {'Basse'=>[basse,avant.sum{|p|p[1].size}],'Chant'=>[chant,avant.sum{|p|p[0].size}]}.each do |voix,(suite,rang)|
      suite=suite.map{|n,d|raise "#{nom}: durée #{d}" unless d.between?(1,255);[n==0 ? 0 : n-Musique::BASE,d]}
      notes.concat(suite.map(&:first))
      sortie << "#{voix}#{nom}\n" << octets[suite[0...rang]]
      sortie << "#{voix}#{nom}B\n" << octets[suite[rang..]] << "    dc.b 0,0\n"
    end
    sortie << "Frappe#{nom}\n" << octets[Musique.frappe(air)] << "    dc.b 0,0\n"
    table << "    dc.l Basse#{nom},Chant#{nom},Frappe#{nom}\n"
    warn "#{nom}: #{chant.sum(&:last)/25.0} s"
  end
  # La fin commence au thème d'Eira, puis revient toujours à lui.
  table << "    dc.l BasseMinesB,ChantMinesB,FrappeMines\n"
  sortie << "    even\nAirs\n" << table.join << "PeriodesMusique\n    dc.w "
  sortie << (1..notes.max).map{|n|Musique.periode(n+Musique::BASE)}.join(',') << "\n"
  File.write('out/musique.i',sortie)
end
