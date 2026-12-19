# Cimes, village et barrière, en coordonnées du cadre 320 × 200.
PERIODES = {37 => 12, 153 => 2, 185 => 1}
ENTETE = "P6\n416 285\n255\n".b

def lignes(chemin)
  File.open(chemin, 'rb') do |f|
    raise "Unexpected image format in #{chemin}" unless f.read(ENTETE.size) == ENTETE
    PERIODES.keys.map do |y|
      f.seek(ENTETE.size + ((38 + y) * 416 + 48) * 3)
      ligne = f.read(320 * 3)
      raise "Short image in #{chemin}" unless ligne && ligne.size == 960
      ligne
    end
  end
end

# Comparer les mêmes 319 pixels aux deux positions possibles. Le vote
# tolère les petits changements dus aux flocons sur les deux premiers plans.
def avance?(avant, apres)
  fixe = mobile = 0
  957.times do |i|
    c = apres.getbyte(i)
    fixe += 1 if c == avant.getbyte(i)
    mobile += 1 if c == avant.getbyte(i+3)
  end
  mobile > fixe
end

dossier, modele, debut, duree = ARGV
debut = Integer(debut)
duree = Integer(duree)
raise 'Expected a positive multiple of 12' unless duree.positive? && duree % 12 == 0
pas = PERIODES.keys.map { [] }
avant = nil
(debut..debut+duree).each do |n|
  apres = lignes(File.join(dossier, format('f%05d.ppm', n)))
  if avant
    apres.each_with_index do |ligne, i|
      pas[i] << n if avance?(avant[i], ligne)
    end
  end
  avant = apres
end
PERIODES.each_with_index do |(y, periode), i|
  attendu = duree / periode
  ecart = pas[i].each_cons(2).find { |a,b| b-a != periode }
  raise "#{modele} y=#{y} irregular steps at #{ecart.inspect}" if ecart
  raise "#{modele} y=#{y} expected #{attendu} steps, got #{pas[i].size}" unless pas[i].size == attendu
  puts "#{modele} y=#{y} steps=#{attendu} interval=#{periode}"
end
