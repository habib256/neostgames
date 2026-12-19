# Prédiction réversible sur des mots 68000, avant compression sans perte.
# Les intervalles en octets sont disjoints et ne changent jamais de taille.
class Prediction
  attr_reader :blocs

  def initialize(original)
    @original = original
    @flux = original.dup
    @blocs = []
    @zones = []
  end

  # Voisin en mots : positif pour un plan décalé à gauche, négatif à
  # droite, zéro pour des trajectoires codées par différence arithmétique.
  def ajouter(offset, taille, pas, voisin)
    fin = offset + taille
    raise 'Invalid predictor range' unless offset >= 0 && fin <= @flux.size &&
      [offset, taille, pas].all?(&:even?) && pas.between?(2,65534) &&
      pas < taille && voisin.abs*2 < pas && voisin.abs <= 127
    raise 'Overlapping banks' if @zones.any? { |a,b| a < fin && offset < b }
    @zones << [offset,fin]
    # Les premiers mots sans voisin à gauche restent bruts.
    debut = offset + pas + [0,-2*voisin].max
    while debut < fin
      n = [(fin-debut)/2,65536].min
      @blocs << [debut,pas,voisin,n-1]
      debut += 2*n
    end
  end

  def transformer(inverse)
    # La fenêtre source peut recouvrir la cible déjà reconstruite.
    mots = @flux.unpack('n*')
    source = inverse ? mots : mots.dup
    @blocs.each do |offset,pas,voisin,dernier|
      debut = offset/2
      (debut..debut+dernier).each do |i|
        j = i-pas/2
        a = source[j]
        if voisin.zero?
          mots[i] = (mots[i] + (inverse ? a : -a)) & 65535
        else
          b = source[j+voisin]
          predit = voisin > 0 ? (a<<1)|(b>>15) : (a>>1)|(b<<15)
          mots[i] ^= predit & 65535
        end
      end
    end
    mots.pack('n*') + (@flux.size.odd? ? @flux[-1] : ''.b)
  end

  def encoder
    @flux = transformer(false)
    raise 'Predictor round-trip failed' unless transformer(true) == @original
    @flux
  end

  def table
    @blocs.map { |offset,pas,v,n| [offset,pas,2*v,n].pack('Nnnn') }.join.b + [0].pack('N')
  end
end
