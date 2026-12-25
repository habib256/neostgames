# « La grande glisse », air original en ré mineur, et « Les cristaux » pour
# les grottes. Trois voix à 50 Hz : A basse et batterie, B mélodie, C accords
# ou écho. Chaque trame est déjà un jeu de registres R0 à R10 ; le jeu ne fait
# que les recopier. Une croche dure dix trames, soit 150 à la noire.
Dir.chdir(__dir__) unless ARGV.include?('--build')
CROCHE=10
MESURE=8*CROCHE
DEMI={'C'=>0,'D'=>2,'E'=>4,'F'=>5,'G'=>7,'A'=>9,'B'=>11}
ACCORDS={'Dm'=>[38,62,65,69],'Bb'=>[34,62,65,70],'F'=>[41,60,65,69],'C'=>[36,60,64,67],
         'Gm'=>[43,62,67,70],'A'=>[33,61,64,69]}
def midi(nom)
  return nil if nom=='r'
  n,alt,oct=nom.match(/\A([A-G])([#b]?)(\d)\z/).captures
  12*(oct.to_i+1)+DEMI.fetch(n)+{''=>0,'#'=>1,'b'=>-1}[alt]
end
def periode(m)=(125000/(440*2**((m-69)/12.0))).round.clamp(1,4095)

SECTIONS={
  'Entree'=>['Dm Bb F C','r:8 | r:8 | r:8 | r:4 A4 C5 D5 E5',:contretemps],
  'A'=>['Dm Bb F C Dm Bb C Dm',
    'F5:3 E5 D5:2 A4:2 | D5:3 F5 Bb5:2 A5 G5 | A5:3 G5 F5:2 C5:2 | E5:3 F5 G5:2 E5:2 |
     F5:3 E5 D5:2 F5 A5 | Bb5:3 A5 G5 F5 D5 F5 | G5:2 E5 G5 C6:2 Bb5 G5 | A5:2 F5 E5 D5:3 r',:contretemps],
  'A2'=>['Dm Bb F C Dm Bb C Dm',
    'F5:3 E5 D5:2 A4:2 | D5:3 F5 Bb5:2 A5 G5 | A5:3 G5 F5:2 A5:2 | C6:3 Bb5 G5:2 E5:2 |
     F5 E5 D5 F5 A5:2 D6:2 | D6:3 C6 Bb5 A5 F5 D5 | E5 G5 C6:2 Bb5 G5 E5 C5 | D5:6 r:2',:harpe],
  'B'=>['F C Dm Bb F C Gm A',
    'C6:3 A5 F5:2 A5 C6 | C6:2 Bb5 A5 G5:4 | A5:3 F5 D5:2 F5 A5 | Bb5:2 A5 G5 F5:4 |
     C6:3 A5 F5:2 A5 C6 | E6:2 D6 C6 G5:2 C6:2 | D6:2 Bb5 A5 G5:2 Bb5:2 | A5:3 G5 E5:2 C#5:2',:contretemps],
  'Pont'=>['Gm Dm Bb F Gm Dm Bb A',
    'Bb5:4 A5:2 G5:2 | A5:4 F5:2 D5:2 | D5:2 F5:2 Bb5:3 A5 | A5:6 r:2 |
     Bb5:4 C6:2 D6:2 | A5:4 D6:2 A5:2 | Bb5:2 A5:2 F5:2 G5:2 | E5:4 C#5:2 A4:2',:harpe],
  'Grotte'=>['Dm Dm Bb Bb Gm Gm A A',
    'D5:4 A5:4 | F5:3 E5 D5:4 | D5:4 Bb5:4 | A5:3 G5 F5:4 |
     G5:4 D5:4 | Bb4:2 D5:2 G5:4 | E5:4 A5:4 | C#5:6 r:2',:echo]}
VIDE=[1,1,1,0x38,0,0,0,0].freeze # périodes A B C, mélange, volumes A B C, bruit

def rend(accords,chant,mode)
  accords=accords.split
  mesures=chant.split('|').map{|m|m.split.map{|n|a,d=n.split(':');[midi(a),(d||1).to_i]}}
  raise "#{mesures.size} mesures" unless mesures.size==accords.size
  t=Array.new(accords.size*MESURE){VIDE.dup}
  bruit=lambda do |i,voie,periode,volume|
    t[i][3]&=~(8<<voie);t[i][7]=periode;t[i][4+voie]=[t[i][4+voie],volume].max
  end
  grotte=mode==:echo
  accords.each_with_index do |nom,m|
    basse,*notes=ACCORDS.fetch(nom)
    o=m*MESURE
    raise "mesure #{m+1}" unless mesures[m].sum(&:last)==8
    # Mélodie : attaque franche, tenue douce, vibrato tardif, fin détachée.
    p=o;temps=0
    mesures[m].each do |n,d|
      if n
        # Les temps forts restent dans l'accord.
        warn "#{nom}, mesure #{m+1}: note #{n} hors accord" if temps%8==0 && !notes.any?{|x|(x-n)%12==0}
        l=d*CROCHE
        l.times do |k|
          v=[12,13,13,12,12,11][k]||[11-(k-6)/14,9].max
          v=[v-2,0].max if grotte
          v=[6,3][2-(l-k)] if l-k<=2
          t[p+k][1]=periode(n+(k>14 ? 0.13*Math.sin((k-14)*0.75) : 0));t[p+k][5]=v
        end
      end
      p+=d*CROCHE;temps+=d
    end
    # Basse : elle saute à l'octave, ou tient une pédale dans la grotte.
    (grotte ? [[0,4,0],[4,2,7],[6,2,0]] : [[0,2,0],[2,1,12],[3,1,0],[4,2,0],[6,1,12],[7,1,7]]).each do |c,d,ecart|
      l=d*CROCHE
      (l-2).times{|k|t[o+c*CROCHE+k][0]=periode(basse+ecart);t[o+c*CROCHE+k][4]=[12-k/(grotte ? 5 : 3),grotte ? 5 : 7].max}
    end
    # Batterie sur la voix de basse : grosse caisse, caisse claire.
    (grotte ? [0] : [0,4]).each{|c|[57,49,42].each_with_index{|n,k|t[o+c*CROCHE+k][0]=periode(n);t[o+c*CROCHE+k][4]=14-k/2}}
    unless grotte
      claire=[2,6];claire+=[7,7.5] if m%8==7
      claire.each{|c|6.times{|k|i=o+(c*CROCHE).to_i+k;break if i>=t.size;t[i][3]|=1 if k<2;bruit.(i,0,9+k/2,[13,12,10,8,6,4][k])}}
      [1,3,5].each{|c|2.times{|k|bruit.(o+c*CROCHE+k,2,2,7-3*k)}}
    end
    case mode
    when :contretemps
      [1,3,5,7].each{|c|7.times{|k|i=o+c*CROCHE+k;t[i][2]=periode(notes[k/2%3]);t[i][6]=[10,10,9,8,7,5,3][k]}}
    when :harpe
      8.times{|c|n=notes[[0,1,2,1][c%4]]+(c%8==6 ? 12 : 0);CROCHE.times{|k|i=o+c*CROCHE+k;t[i][2]=periode(n);t[i][6]=[t[i][6],9-k*2/3].max}}
    end
  end
  # Dans la grotte, la troisième voix répond une croche et demie plus tard.
  t.each_index{|i|j=i-15;next if j<0;t[i][2]=t[j][1]+1;t[i][6]=[t[j][5]-4,0].max} if grotte
  t.map{|a,b,c,mel,va,vb,vc,br|[a&255,a>>8,b&255,b>>8,c&255,c>>8,br,mel,va,vb,vc]}
end

rendues=SECTIONS.transform_values{|s|rend(*s).each_slice(MESURE).to_a}
blocs=rendues.values.flatten(1).uniq
rang=->(noms){noms.flat_map{|n|rendues[n].map{|b|blocs.index(b)}}}
piste=rang.(%w[Entree A A2 B A Pont B A2])
grotte=rang.(%w[Grotte])

# Bruitages sur la voix C, dans la gamme de l'air. Une trame : période,
# volume, bruit. Le numéro sert de priorité : une rune ne coupe pas un exploit.
note=->(n,l,v=11){(0...l).map{|k|[periode(n),[v-k/2,1].max,0]}}
suite=->(ns,l,v=11){ns.flat_map{|n|note.(n,l,v)}}
bruits={}
[74,77,79,81,84,86,89,93].each_with_index{|n,i|bruits["S_RUNE#{i}"]=note.(n,2,9)+note.(n+12,6,9)}
bruits['S_NEIGE']=(0...8).map{|k|[0,9-k,18+k]}
bruits['S_SAUT']=(0...9).map{|k|[periode(62+k*1.6),10-k/2,0]}
bruits['S_MONTURE']=suite.([62,69,74],4)
bruits['S_COFFRE']=suite.([74,77,81,86],3)
bruits['S_FIGURE']=suite.([69,74,81],3)
bruits['S_PONT']=suite.([65,69,72],3)
bruits['S_NIVEAU']=suite.([74,81,86,93],5,12)
bruits['S_BUT']=suite.([74,78,81,86,81,86],4,12)
bruits['S_TURBO']=suite.([62,65,69,74,77,81,86],2,13)
bruits['S_CHUTE']=(0...16).map{|k|[periode(60-k*1.5),12-k/2,k<8 ? 24 : 0]}
bruits['S_AVALANCHE']=(0...45).map{|k|[0,13-k/4,31]}
File.binwrite('out/air.bin',blocs.flatten.pack('C*'))
File.open('out/air.i','w') do |f|
  f.puts '; Produit par air.rb.',"PAS_BLOC equ #{MESURE*11}","MESURE_AIR equ #{MESURE}"
  bruits.keys.each_with_index{|n,i|f.puts "#{n} equ #{i}"}
  {'AirPiste'=>piste,'AirGrotte'=>grotte}.each{|n,l|f.puts n;l.each_slice(16){|x|f.puts "    dc.w #{x.map{|b|b}.join(',')}"};f.puts '    dc.w -1'}
  f.puts 'Sons',"    dc.w #{bruits.keys.map{|n|"#{n}_D-Sons"}.join(',')}"
  bruits.each{|n,l|f.puts "#{n}_D";l.each{|p,v,b|f.puts "    dc.b #{p>>8},#{p&255},#{v},#{b}"};f.puts '    dc.w -1'}
end
warn "air: #{blocs.size} mesures, #{blocs.size*MESURE*11} octets, #{piste.size*MESURE/50.0} s puis #{grotte.size*MESURE/50.0} s"
