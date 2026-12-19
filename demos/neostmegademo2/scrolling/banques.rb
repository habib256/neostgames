require_relative '../../../sdk/tools/prediction'

# Rechercher les octets réellement inclus plutôt que figer des adresses
# qui changent au moindre réassemblage du PRG.
def predictions(nom,prg)
  filtre=Prediction.new(prg)
  banque=lambda do |fichier|
    b=File.binread(fichier)
    debut=prg.index(b)
    raise "Missing or ambiguous bank: #{fichier}" unless debut && !prg.index(b,debut+1)
    [debut,b.size]
  end
  plans=lambda do |voisin,*noms|
    noms.each do |n|
      debut,taille=banque.call("out/#{n}.bin")
      raise n unless taille%16==0
      filtre.ajouter(debut,taille,taille/16,voisin)
    end
  end
  case nom
  when 'FORGES'
    plans.call(-5,*%w[colosse gardien wagon roue])
    plans.call(4,*%w[fAtelier fRail fSol])
  when 'GIVRE'
    plans.call(-5,*%w[gPylone gCabine gSapins])
    plans.call(4,*%w[gVillage gSol])
    debut,taille=banque.call('out/flocons.bin')
    proche=104*256*4
    raise nom unless taille==proche+44*128*4
    filtre.ajouter(debut,proche,104*4,0)
    filtre.ajouter(debut+proche,taille-proche,44*4,0)
  when 'VALBRUME'
    plans.call(-5,*%w[vbFort vbRuines vbNuage vbNef vbVasque vbVolA vbVolB vbVolC])
    plans.call(5,'toits')
    plans.call(4,'arches')
  when 'VIBE'
    debut,taille=banque.call('../vibedemo/out/points.bin')
    filtre.ajouter(debut,taille,320*2,0)
  end
  filtre
end
