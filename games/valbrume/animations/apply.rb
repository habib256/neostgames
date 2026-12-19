# Les retouches sont des poses indexées complètes, avant compression et
# changement de palette. Aucune conversion supplémentaire sur le 68000.
require 'json'
require 'open3'

module ValbrumeEdits
  BASICS = %w[Forge Walk Run Jump Duck Climb Swing Block Hurt Mine Lift Drink Guard Torch Victory].freeze
  EXTRA = ['Battle jump','Recovery','Crouch walk','Low sweep','Uppercut','Overhead','Charged smash',
           'Guard step','Shoulder rush','Back dodge','Low dodge','Feint',
           'Dagger thrust','Low thrust','Kick','Diving hammer','Shield bash',
           'Salute','Taunt','Low guard','Dazed','Fall','Rise','Winded','Inspect','War cry','Quake','Fire orb'].freeze
  LENGTHS = (BASICS + EXTRA).to_h { |name| [name,16] }.merge(
    'Walk'=>32, 'Run'=>32, 'Recovery'=>8, 'Crouch walk'=>8,
    'Death tumble'=>10, 'Retreat'=>8, 'Idle'=>8, 'Hello'=>24
  ).merge(EXTRA[7,20].to_h { |name| [name,8] }).freeze
  PATH = File.join(__dir__,'edits.json')

  def self.load_file(path)
    parse(JSON.parse(File.read(path)))
  end

  def self.parse(doc)
    raise 'Invalid motion project' unless doc.is_a?(Hash) && doc['version']==1 && doc['clips'].is_a?(Array)
    edits = {}
    doc['clips'].each do |clip|
      raise 'Invalid motion' unless clip.is_a?(Hash)
      next unless clip['actor']=='Iron Dwarf'
      name = clip.fetch('action')
      name = 'Dagger thrust' if name=='Punch' # Ancien nom dans les projets exportés.
      name = 'Low thrust' if name=='Haft strike'
      frames = clip.fetch('frames')
      # Les anciens projets ne retouchent que la première pose du repos.
      frames=frames+Array.new(7) if name=='Idle' && frames.is_a?(Array) && frames.size==1
      raise "Duplicate motion #{name}" if edits.key?(name)
      unless clip['w']==64 && clip['h']==48 && frames.is_a?(Array) && frames.size==LENGTHS.fetch(name)
        raise "Invalid dwarf dimensions or frame count for #{name}"
      end
      frames.each_with_index do |frame,k|
        next if frame.nil?
        unless frame.is_a?(String) && frame.bytesize==64*48 && frame.match?(/\A[0-9a-f.]+\z/) && frame.match?(/[0-9a-f]/)
          raise "Invalid dwarf pixels for #{name} frame #{k+1}"
        end
      end
      edits[name] = frames
    end
    # La retraite relit les mêmes images à rebours. Signaler une ambiguïté
    # plutôt que choisir arbitrairement l'une des retouches.
    if edits['Retreat']
      step = edits['Guard step'] ||= Array.new(8)
      edits.delete('Retreat').reverse.each_with_index do |frame,i|
        next unless frame
        raise "Conflicting Guard step and Retreat at step #{i+1}" if step[i] && step[i]!=frame
        step[i] = frame
      end
    end
    edits
  end

  def self.forge_project
    @project ||= begin
      data,status = Open3.capture2('node',File.join(__dir__,'hybrid/bank.js'))
      raise 'Forge bank generation failed' unless status.success?
      JSON.parse(data)
    end
  end

  def self.dwarf
    @dwarf ||= begin
      groups=BASICS.zip(NAIN).to_h.merge(EXTRA.zip([BOND,REPRISE,PAS_BAS,*COUPS,LOURD,*GARDE_NAIN,*ASSAUT,*EXERCICES,BRAISE]).to_h)
      forge_project.fetch('clips').each{|c| groups.delete(c.fetch('action'))}
      result=Hybrid.dwarf(groups)
      result.merge('Retreat'=>result.fetch('Guard step').reverse)
    end
  end

  def self.pixels(name,k)
    @edits ||= ENV['ATLAS_ORIGINAL']=='1' || !File.file?(PATH) ? {} : load_file(PATH)
    frame = @edits.dig(name,k)
    # Calcul hors ligne, une fois par génération. Les retouches priment.
    if !frame && ENV['VALBRUME_FORGE']!='0' && ENV['ATLAS_ORIGINAL']!='1'
      @forge ||= parse(forge_project)
      frame = @forge.dig(name,k)
      return dwarf.fetch(name).fetch(k).l if !frame && defined?(BRAISE)
    end
    frame && decode(frame)
  end

  def self.decode(frame)
    frame.chars.map { |c| c=='.' ? -1 : c.hex }.each_slice(64).to_a
  end

  # Une pose de garde peut servir à plusieurs gestes. Remplacer la référence
  # dans la banque finale pour garder les autres gestes intacts.
  def self.banks(cycles,order)
    names = order.map { |i| BASICS.fetch(i) }
    names[3] = 'Battle jump'
    names.concat(['Walk','Run','Recovery'] + EXTRA.drop(3))
    raise 'Unexpected dwarf bank layout' unless cycles.size==names.size
    cycles.map.with_index do |poses,i|
      poses.map.with_index do |pose,k|
        name = names.fetch(i)
        case name
        when 'Walk','Run'
          k = k*2 + (i>=15 ? 1 : 0)
        when 'Recovery'
          name = 'Crouch walk' if k>=8
          k %= 8
        end
        lines = pixels(name,k)
        lines ? Toile.new(64,48).tap { |t| t.l.replace(lines) } : pose
      end
    end
  end
end

if $PROGRAM_NAME==__FILE__
  edits = ValbrumeEdits.load_file(ARGV.fetch(0))
  puts "Validated #{edits.values.sum { |frames| frames.compact.size }} dwarf frames"
end
