# Une touche pendant la préparation ou un flux MIDI ne doivent pas couper
# les entrées. Lire la couleur du fond, sans toucher à la RAM du programme.
require 'open3'
require 'socket'
require 'tmpdir'
root=ENV.fetch('NEOST_ROOT')

def port_libre
  u=UDPSocket.new
  u.bind('127.0.0.1',0)
  u.addr[1]
ensure
  u&.close
end

# Suite des fonds : R préparation, M entrée active, N repos, B hors programme.
def fonds(dossier)
  Dir["#{dossier}/x*.ppm"].sort.map do |f|
    data=File.binread(f)
    raise 'Unexpected screen' unless data.start_with?("P6\n416 285\n255\n")
    # La bordure suit la couleur 0 même quand le TOS redessine le bureau
    # en noir au centre de l'image après la sortie.
    r,v,b=data.byteslice(15+3*(140*416+10),3).bytes
    File.delete(f)
    if r>200 && v==0 && b==0 then 'R'
    elsif r>200 && v==0 && b>200 then 'M'
    elsif r+v+b==0 then 'N'
    else 'B' end
  end.join
end

Dir.mktmpdir do |w|
  disk="#{w}/empty.st"
  File.open(disk,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disk,'-a','-t','80','-h','2','-s','9','::',exception:true)
  {'compact'=>[],'restore'=>['-DRESTAURE=1']}.each do |variante,options|
    Dir.mkdir("#{w}/#{variante}")
    system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt',*options,
           '-o',"#{w}/#{variante}/IKBD.PRG",'tests/ikbd.s',exception:true)
    [['st',104,150],['ste',162,650]].each do |m,rom,t|
      images="#{w}/images"
      Dir.mkdir(images) unless Dir.exist?(images)
      essai=lambda do |fin,*args|
        _,log,etat=Open3.capture3("#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
          '--machine',m,'--mem','1m','--disk',disk,'--disk-ro','--gemdos',"#{w}/#{variante}",'--gemdos-ro',
          '--auto','IKBD.PRG','--frames',fin.to_s,'--shot-from',t.to_s,'--shot-every','1',"#{images}/x",*args.map(&:to_s))
        raise log unless etat.success?
        raise "MIDI feed rejected: #{log}" if log.include?('ignoring a datagram') || log.include?('cannot open the UDP ring')
        fonds(images)
      end
      repere=essai.call(t+300)
      debut=repere.index('R')
      pret=repere.index('N',debut || 0)
      raise "#{m}/#{variante}: no preparation" unless debut && pret && pret-debut>=15
      # Témoin sans commande. Une sortie spontanée ne doit pas valider Échap.
      raise "#{m}/#{variante}: unexpected input or exit" unless repere[pret..].match?(/\AN+\z/)
      # Manette puis Échap, après le début de la réception.
      suite=pret+t+15
      escape=suite+20
      gestes=['--joy-at',suite,'08','--joy-at',suite+8,'00',
              '--key-hold',4,'--scancode-at',escape,'01']
      controle=lambda do |nom,s|
        apres=s[pret+1..]
        raise "#{m}/#{variante}, #{nom}: joystick dead" unless apres.include?('M')
        raise "#{m}/#{variante}, #{nom}: joystick stuck" unless apres.match?(/MN/)
        sortie=s.index('B',pret+1)
        raise "#{m}/#{variante}, #{nom}: Escape at #{escape-t}, exit at #{sortie.inspect}" unless
          sortie&.between?(escape-t,escape-t+4) && apres.match?(/B{10}\z/)
      end
      controle.call('idle',essai.call(suite+80,*gestes))
      # Appui et relâchement avant, puis à cheval sur l'installation.
      [debut+6,(debut+pret)/2,pret-5,pret-2,pret-1].each do |k|
        controle.call("key at #{k-pret}",essai.call(suite+80,*gestes,'--scancode-at',t+k,'39'))
      end
      # Active Sensing en continu, bien plus dense qu'un vrai clavier MIDI.
      port=port_libre
      emetteur=UDPSocket.new
      actif=true
      envoi=Thread.new do
        n=0
        while actif
          n+=1
          begin
            emetteur.send("NMR\x01".b+[4242,n].pack('N2')+"\xFE".b,0,'127.0.0.1',port)
          rescue SystemCallError
            # L'émulateur n'écoute pas encore, ou plus.
          end
          sleep 0.002
        end
      end
      begin
        controle.call('MIDI',essai.call(suite+80,*gestes,'--midi-net',"127.0.0.1:#{port_libre}:#{port}"))
      ensure
        actif=false
        envoi.join
        emetteur.close
      end
      puts "#{m}/#{variante}: late key, joystick, Escape and MIDI traffic OK"
    end
  end
end
