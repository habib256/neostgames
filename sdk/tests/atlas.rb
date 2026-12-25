require_relative 'ngfixture'
require_relative '../tools/atlas'

# Deux encres noires distinctes et un trou entre elles. Le PNG doit pouvoir
# repartir directement dans NGTool sans réindexation par les couleurs RVB.
palette = [0,0x123,*([0x456]*13),0]
tile = Toile.new(32,9)
tile.p(3,0,0)
tile.p(5,0,15)
tile.r(0,1,16,1,1)
tile.p(30,8,2)
empty = Toile.new(32,9)
Atlas.add('Hero','Step',[tile,empty],palette:palette)
Dir.mktmpdir do |w|
  Dir.chdir(w) do
    Atlas.write('atlas.html','Test')
    page = ->(path){JSON.parse(File.read(path)[/^const data=(.*)$/,1])}
    strip = ->(doc){Base64.strict_decode64(doc.fetch('clips').first.fetch('src').split(',').last)}
    File.binwrite('source.png',strip.call(page.call('atlas.html')))
    check = lambda do |path,tiles|
      system(NGTOOL,'palette',path,'-o','inks',out:File::NULL,exception:true)
      raise 'Palette mismatch' unless File.binread('inks')==palette.pack('n*')
      system(NGTOOL,'anim',path,'--frame','32x9','-o','poses',out:File::NULL,exception:true)
      ref = StringIO.new(''.b)
      tiles.each{|t|t.decalages(ref)}
      bank = File.binread('poses')
      raise 'Indexed PNG mismatch' unless bank.unpack1('@4n')==tiles.size && bank[(16+4*tiles.size)..]==ref.string
    end
    check.call('source.png',[tile,empty])
    # La page autonome doit relire les deux formats et reproduire les indices.
    atlas = File.expand_path('../tools/atlas.rb',__dir__)
    build = lambda do |*args|
      system({'ATLAS_OUT'=>'viewer.html'},RbConfig.ruby,atlas,*args,out:File::NULL,exception:true)
      page.call('viewer.html')
    end
    %w[masked sparse].product([8,16]).each do |format,shifts|
      system(NGTOOL,'anim','source.png','--frame','32x9','--shifts',shifts.to_s,
             '--format',format,'-o','original.nga',out:File::NULL,exception:true)
      viewer = build.call('original.nga','inks')
      raise 'Wrong bank description' unless viewer.fetch('nga')==
        {'shifts'=>shifts,'format'=>format.capitalize,'pivot'=>[16,4]}
      File.binwrite('again.png',strip.call(viewer))
      check.call('again.png',[tile,empty])
    end
    File.binwrite('again.png',strip.call(build.call('original.nga','inks','1')))
    check.call('again.png',[empty])
    ste = palette.map{|c|c|0x888}
    File.binwrite('ste.pal',ste.pack('n*'))
    File.binwrite('again.png',strip.call(build.call('original.nga','ste.pal')))
    system(NGTOOL,'palette','again.png','--target','ste','-o','result',out:File::NULL,exception:true)
    raise 'STE palette mismatch' unless File.binread('result')==File.binread('ste.pal')
    if ARGV.include?('--studio')
      system('node',File.join(__dir__,'atlas.js'),NGTOOL,exception:true)
      tile.p(3,0,-1)
      tile.p(4,0,0)
      check.call('frame.png',[tile])
      check.call('strip.png',[tile,empty])
    end
    puts 'Atlas: indexed PNG round trip OK'
  end
end
