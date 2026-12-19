require 'base64'
html=File.read('mouvements/duel.html')
%w[Nain Gobelin Arene].each do |nom|
  url='data:image/png;base64,'+Base64.strict_encode64(File.binread("out/#{nom}.png"))
  html.gsub!("__#{nom.upcase}__",url)
end
File.write('out/Duel.html',html.gsub('__BOXES__',File.read('out/zones.json')))
