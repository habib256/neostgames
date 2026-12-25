require_relative '../../../../sdk/tools/prediction'
require_relative '../../../../sdk/tools/pack'

# Filtres réversibles appliqués avant la compression du PRG et des banques.
module Transport
  module_function

  def somme(data)
    data.each_byte.reduce(0){|s,b|(((s<<1)|(s>>31))+b)&0xffffffff}
  end

  # Une compilation de l'encodeur hôte par lot. Chaque bloc reste
  # indépendant et le SDK vérifie son retour à l'identique.
  def optimise(blocs)
    RaidPack.with_optimal{|encode|blocs.map(&encode)}
  end

  # Deux séries de mots entrelacées. Laisser la première paire intacte.
  def chutes(brut)
    prediction=Prediction.new(brut)
    prediction.ajouter(0,brut.size,4,0)
    prediction.encoder
  end

  # Quatre mots du Shifter donnent huit couples de pixels, AB par octet.
  # Les plans peuvent aussi contenir des masques, sans traitement spécial.
  def paires(brut)
    Prediction.pairs(brut)
  end
end
