# Une touche laissée dans l'ACIA ne doit pas rendre le TOS sourd.
require 'tmpdir'
root=ENV.fetch('NEOST_ROOT')
Dir.mktmpdir do |w|
  disk="#{w}/empty.st"
  File.open(disk,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disk,'-a','-t','80','-h','2','-s','9','::',exception:true)
  {'silent'=>[],'polled'=>['-DLECTURE=1']}.each do |variante,options|
    Dir.mkdir("#{w}/#{variante}")
    system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt',*options,
           '-o',"#{w}/#{variante}/EXIT.PRG",'tests/sortie.s',exception:true)
    [['st',104,150],['ste',162,650]].each do |m,rom,t|
      essai=lambda do |*args,images: false|
        log="#{w}/log"
        dossier="#{w}/images"
        Dir.mkdir(dossier) unless Dir.exist?(dossier)
        captures=images ? ['--shot-from',t.to_s,'--shot-every','1',"#{dossier}/x"] : []
        File.delete(log) if File.exist?(log)
        system("#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
               '--machine',m,'--mem','1m','--disk',disk,'--disk-ro','--gemdos',"#{w}/#{variante}",'--gemdos-ro',
               '--auto','EXIT.PRG','--frames',(t+500).to_s,'--console-log',log,
               *captures,*args.map(&:to_s),out:File::NULL,err:"#{w}/err",exception:true)
        rouges=Dir["#{dossier}/x*.ppm"].sort.map do |f|
          data=File.binread(f)
          File.delete(f)
          raise 'Unexpected screen' unless data.start_with?("P6\n416 285\n255\n")
          # La bordure montre la couleur 0, quel que soit le contenu du bureau.
          r,v,b=data.byteslice(15+3*(140*416+10),3).bytes
          r>200 && v==0 && b==0
        end
        texte=File.binread(log)
        raise "#{m}/#{variante}: no report" unless texte.include?('READY') && texte.match?(/TOS=\w+/)
        [rouges,texte[/CODE=(\w+)/,1],texte[/TOS=(\w+)/,1]]
      end
      rouges,code,tos=essai.call(images: true)
      debut=rouges.index(true)
      fin=rouges.rindex(true)
      raise "#{m}/#{variante}: no red window" unless debut && fin-debut>=30
      # Sans nouvelle touche, le témoin doit conclure à l'absence de clavier.
      raise "#{m}/#{variante}: false report" unless [code,tos]==%w[NONE DEAF]
      ensuite=['--scancode-at',t+fin+100,'1e']
      [debut+8,(debut+fin)/2,fin-6,fin-2].each do |k|
        _,code,tos=essai.call('--scancode-at',t+k,'39',*ensuite)
        raise "#{m}/#{variante}: TOS keyboard dead after a key at #{k-fin}" unless tos=='ALIVE'
        raise "#{m}/#{variante}: Space taken for Escape" unless code=='NONE'
      end
      if variante=='polled'
        rouges,code,tos=essai.call('--scancode-at',t+debut+15,'01',*ensuite,images: true)
        raise "#{m}: polled Escape ignored" unless code=='ESC' && rouges.rindex(true)<fin-10
        raise "#{m}: TOS keyboard dead after Escape" unless tos=='ALIVE'
      end
      puts "#{m}/#{variante}: key input and TOS keyboard after exit OK"
    end
  end
end
