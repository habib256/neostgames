# Aperçu silencieux, en plein terminal. FFmpeg décode les médias, Ghostty
# conserve l'image visible pendant le transfert de la suivante (protocole Kitty).
require 'io/console'
require 'io/wait'
require 'zlib'
require 'base64'
require 'open3'

abort 'Usage: ruby tools/ghostty.rb IMAGE_OR_VIDEO' unless ARGV.size==1
abort 'Run directly in a Ghostty terminal' unless STDIN.tty? && STDOUT.tty? && ENV['TERM_PROGRAM']=='ghostty'
path = File.realpath(ARGV.first)
info,status = Open3.capture2('ffprobe','-v','error','-select_streams','v:0',
  '-show_entries','stream=width,height','-of','csv=p=0',path)
w,h = info.split(',').map(&:to_i)
abort 'No video stream' unless status.success? && w.to_i>0 && h.to_i>0
# Limiter le débit du terminal, conserver les pixels entiers des captures ST.
scale = [1.0,832.0/w,570.0/h].min
width,height = [(w*scale).round,1].max,[(h*scale).round,1].max
fps = 25
clock = ->{Process.clock_gettime(Process::CLOCK_MONOTONIC)}
command = ['ffmpeg','-nostdin','-v','error','-i',path,'-map','0:v:0',
           '-vf',"scale=#{width}:#{height}:flags=neighbor,fps=#{fps}",
           '-pix_fmt','rgb24','-f','rawvideo','-']
begin
  print "\e[?1049h\e[?25l\e[2J"
  STDIN.raw do
    IO.popen(command,'rb') do |io|
      start = nil
      count = 0
      visible = 0
      previous = nil
      bytes = width*height*3
      loop do
        frame = io.read(bytes)
        break unless frame
        abort 'Incomplete frame' unless frame.bytesize==bytes
        start ||= clock.call
        remaining = start+count.to_f/fps-clock.call
        count += 1
        break if STDIN.wait_readable([remaining,0].max) && STDIN.getch
        next if remaining < -1.0/fps
        rows,cols = STDOUT.winsize
        # Une cellule mesure environ deux fois sa largeur en hauteur.
        columns = [[cols,(rows*2.0*w/h).floor].min,1].max
        lines = [[(columns*0.5*h/w).round,1].max,rows].min
        placement = [frame,rows,cols]
        next if placement==previous
        # Réécrire un ID supprime ses placements. Alterner deux ID pour
        # ne jamais retirer le premier plan pendant le décodage du suivant.
        back = visible==1 ? 2 : 1
        data = Base64.strict_encode64(Zlib.deflate(frame,1))
        header = "a=t,i=#{back},f=24,o=z,s=#{width},v=#{height},"
        packet = +''
        (0...data.size).step(4096) do |offset|
          more = offset+4096<data.size ? 1 : 0
          packet << "\e_G#{header}q=2,m=#{more};#{data.byteslice(offset,4096)}\e\\"
          header = ''
        end
        packet << "\e[?2026h\e[#{1+(rows-lines)/2};#{1+(cols-columns)/2}H"
        packet << "\e_Ga=p,i=#{back},p=1,z=#{count},C=1,c=#{columns},r=#{lines},q=2\e\\"
        packet << "\e[?2026l"
        STDOUT.write(packet)
        STDOUT.flush
        visible = back
        previous = placement
      end
      if count==1
        STDIN.getch
      elsif count==0
        abort 'No decoded frames'
      end
    end
  end
rescue Interrupt
  # Restaurer aussi le terminal lors d'une interruption externe.
ensure
  print "\e[?2026l\e_Ga=d,d=I,i=1,q=2\e\\\e_Ga=d,d=I,i=2,q=2\e\\\e[?25h\e[?1049l"
end
