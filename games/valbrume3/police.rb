# Police 8 x 8 des panneaux et de la série.
require_relative '../../assets/valbrume/lettres'
FONT.merge!('5'=>[31,16,30,1,1,17,14],'6'=>[14,16,30,17,17,17,14],'7'=>[31,1,2,4,8,8,8],
            '8'=>[14,17,17,14,17,17,14],'9'=>[14,17,17,15,1,1,14],
            '+'=>[0,1,2,20,8,0,0],'.'=>[0,0,0,0,0,4,4],'&'=>[0,4,4,31,4,4,0]) # '+' est une coche, '&' un plus
File.binwrite('out/police.bin',(32..95).flat_map{|c|(FONT[c.chr]||[0]*7).map{|v|v<<2}+[0]}.pack('C*'))
