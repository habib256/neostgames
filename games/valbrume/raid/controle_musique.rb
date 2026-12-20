# Comparer la sortie du PSG émulé à la partition d'origine, avant
# compression. Les bruitages empruntent C et parfois la période du bruit.
require_relative 'generators/partition'

def controle_musique(trace,fichier,attendus)
  ym=File.binread(fichier)
  raise 'Invalid YM capture' unless ym.start_with?('YM6!LeOnArD!')
  audio=ym.byteslice(34..).split("\0",4).last
  acte=-1
  precedent=nil
  pistes=nil
  harmonie=nil
  vus=[]
  reponses=[]
  dernier=[0,0]
  origine=nil
  position=0
  trace.each_with_index do |h,n|
    top=h.fetch('SignalVbl')
    if top==1 && h['Vague']==1 && h['SousPas']==1
      acte+=1 unless h.fetch('FilmMer')==3
      pistes=Partition.pistes(acte)
      harmonie=Partition.accords(acte)
      precedent=nil
    end
    next if !pistes || h['Vague']==0 || top==0 || top==precedent || trace[n+1]&.fetch('SignalVbl')==top
    # Le temps logique s'arrête pendant le retour au TOS.
    style=h.fetch('Arrangement')
    partition=pistes.fetch(style)
    if precedent.nil?
      position=0
      origine=style
    elsif style!=origine
      raise "Off-beat transition at #{n}" unless (top-1)%24==0
      position=0 if pistes.fetch(origine).size!=partition.size
      origine=style
    end
    vus << style unless vus.include?(style)
    raise "Skipped VBL at #{n}" if precedent && top!=precedent+1
    attendu=partition.fetch(position).bytes
    appel=h.fetch('ReponseMusicale')
    etat=[appel,h.fetch('NoteReponse')]
    if etat!=dernier
      raise "Off-grid reply at #{n}" unless position%6==0
      if appel!=0
        numero=dernier.first==appel ? dernier.last+1 : 1
        raise "Skipped reply note at #{n}" unless etat.last==numero
      end
      dernier=etat
    end
    if appel!=0
      raise "Reply during cadence at #{n}" if style>=5
      reponses << appel unless reponses.include?(appel)
      accord=harmonie.fetch(position/96+(style>=3 ? 24 : 0))
      degre=Partition::REPONSES.fetch(appel).fetch(h.fetch('NoteReponse')-1)
      note=Partition.cloche(accord,degre).fetch(position%6)
      [2,3,6,7,9].each_with_index{|r,i|attendu[r]=note.getbyte(i)}
    end
    obtenu=audio.byteslice((n-1)*16,11).bytes
    obtenu[7]&=63
    registres=h['SonActif']==0 ? (0..10) : [0,1,2,3,8,9]
    registres.each do |r|
      raise "Act #{acte} frame #{n} R#{r}: #{obtenu[r]} instead of #{attendu[r]} (#{style}, #{position})" if obtenu[r]!=attendu[r]
    end
    precedent=top
    position=(position+1)%partition.size
  end
  if attendus.include?(5)
    raise "Missing combat replies: #{[1,2,3]-reponses}" unless reponses.sort==[1,2,3]
  end
  raise "Missing arrangements: #{attendus-vus}" unless (attendus-vus).empty?
end
