require_relative '../../sdk/tools/font'

# Conserver l'alphabet historique et ses trois variantes. Chaque générateur
# peut ajouter ses propres signes sans modifier les motifs de base du SDK.
FONT=NgUI::Font::FIVE_BY_SEVEN.slice(*'ABCDEFGHIJKLMNOPQRSTUVWXYZ12340-/ '.chars).merge(
  'I'=>[31,4,4,4,4,4,31], 'N'=>[17,25,25,21,19,19,17], 'W'=>[17,17,17,21,21,27,17])

def texte(l,x,y,s,z,c)
  NgUI::Font.draw_5x7(l,x,y,s,c,scale:z,glyphs:FONT)
end
