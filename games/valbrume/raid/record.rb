require_relative '../../../sdk/tools/headless'
require 'zlib'
Dir.chdir(File.expand_path('..',__dir__))

def profil(generation,mode,score,version=1,jeu='VBRM')
  corps = [jeu,version,20,generation,mode,score].pack('a4nnNnn')
  corps+[Zlib.crc32(corps)].pack('N')
end

def reprise(generation,mode,score,acte=2)
  corps = ['VBRM',2,30,generation,mode,score,acte,3,1,1750,2].pack('a4nnNn7')
  corps+[Zlib.crc32(corps)].pack('N')
end

[['st',280],['ste',780]].each do |m,t|
  NgHeadless.with_program('out/RAID.PRG') do |disk,dir|
    w = File.dirname(dir)
    run = lambda do |change:true,ro:false,play:false|
      cmd = NgHeadless.program_command(m,disk,"#{dir}/RAID.PRG",writable:!ro)
      cmd.push('--joy-at',t.to_s,'02','--joy-at',(t+10).to_s,'00') if change
      if play
        15.times do |i|
          f = t+15*i
          cmd.push('--joy-at',f.to_s,'80','--joy-at',(f+4).to_s,'00')
        end
      end
      quit = t+(play ? 340 : 40)
      cmd.push('--scancode-at',quit.to_s,'01','--frames',(quit+100).to_s,'--screenshot',"#{w}/screen")
      system(*cmd,out:File::NULL,err:"#{w}/log",exception:true)
      green = m=='st' ? "\x00\xee\x00".b : "\x00\xff\x00".b
      raise 'Desktop not restored' unless File.binread("#{w}/screen").scan(green).size>6000
      Dir["#{dir}/*"].reject{|f|f.end_with?('PRG')}.sort.map{|f|File.binread(f)}
    end
    raise 'Unexpected default write' unless run.call(change:false).empty?
    # Le PRG de développement démarre en Normal (code 1) depuis la RC30.
    # Deux pressions successives sur Bas donnent Hard (2), puis Easy (0).
    a = profil(1,2,0)
    raise 'First save' unless run.call==[a]
    b = profil(2,0,0)
    raise 'Reload difficulty' unless run.call==[a,b]
    one,two = Dir["#{dir}/*"].reject{|f|f.end_with?('PRG')}.sort
    raise 'Read-only disk' unless run.call(ro:true)==[a,b]
    File.binwrite(one,profil(3,0,1250))
    [profil(4,1,2500)[0,17],profil(4,1,2500).succ,profil(4,3,2500)].each do |bad|
      File.binwrite(two,bad)
      raise 'Invalid slot recovery' unless run.call==[profil(3,0,1250),profil(4,1,1250)]
    end
    [profil(5,1,0,3),profil(5,1,0,1,'GAME')].each do |bad|
      File.binwrite(two,bad)
      raise 'Incompatible file overwritten' unless run.call==[profil(3,0,1250),bad]
    end
    File.binwrite(one,reprise(10,0,2400))
    [reprise(11,1,3200)[0,24],reprise(11,1,3200,3)].each do |bad|
      File.binwrite(two,bad)
      raise 'Checkpoint recovery' unless run.call==[reprise(10,0,2400),reprise(11,1,2400)]
    end
    File.binwrite(one,profil(0xffffffff,0,0))
    File.binwrite(two,profil(0,0,0))
    saved = run.call(change:false,play:true)
    score = saved.first.unpack1('@14n')
    raise "Combat score #{score}" unless score>0 && saved==[profil(1,0,score),profil(0,0,0)]
    raise 'Idle session changed record' unless run.call(change:false)==saved
    puts "#{m}: record #{score}, difficulty, rollover, recovery, incompatible and read-only saves OK"
  end
end
