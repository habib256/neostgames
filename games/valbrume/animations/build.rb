require 'tmpdir'
require_relative 'anchors'
require_relative 'apply'
ENV['ATLAS_ORIGINAL']='1'
require_relative '../../../sdk/tools/atlas'

# Une composition dérivée doit conserver la provenance de ses pièces.
# Les six cycles directs sont aussi comparés pixel par pixel par migration.js.
module ValbrumeAtlas
  RIGS=[]
  def self.add(actor,action,frames,engine: nil,rigs: nil,**options)
    rigs ||= frames.map{|t|t.instance_variable_get(:@hybrid_points)}
    raise "Missing skeleton #{actor} / #{action}" unless rigs.size==frames.size && rigs.all?{|r|r && r.size>=2}
    RIGS << {actor:actor,action:action,rigs:rigs}
    unless engine
      engines=frames.map{|t| t.instance_variable_get(:@hybrid_engine)}.uniq
      raise "Missing or mixed renderer for #{actor} / #{action}: #{engines}" unless engines.one? && engines.first
      engine=engines.first
    end
    Atlas.add(actor,action,frames,engine:engine,**options)
  end
end

# Les générateurs du jeu écrivent dans out. Isoler ces écritures même si
# une autre compilation de Valbrume tourne en parallèle.
Dir.mktmpdir do |tmp|
  Dir.chdir(tmp) do
    Dir.mkdir('out')
    require_relative '../salle/banques'
    require_relative '../salle/garde'
    require_relative '../raid/generators/chute'
    dwarf = 'Iron Dwarf'
    goblin = 'Brisecroc'
    forge = ValbrumeEdits.forge_project.fetch('clips').to_h { |c| [c.fetch('action'),c] }
    add_dwarf = lambda do |name,frames,**options|
      if (clip = forge[name])
        options[:engine]='bank'
        options[:rigs]=clip.fetch('rigs')
        options[:stowed] = %w[Walk Run Idle Hello Jump].include?(name)
        frames = clip.fetch('frames').map { |f| ValbrumeEdits.decode(f) }
        points = clip.fetch('track').map { |row| row.fetch('anchors') }
      else
        frames=ValbrumeEdits.dwarf.fetch(name)
        points=frames.each_index.map { |k| Anchors.points(name,k) }
      end
      ValbrumeAtlas.add(dwarf,name,frames,palette: PALETTE,bank: name!='Jump',
                anchors: points.all? ? points : nil,**options)
    end
    # Les demi-pas sont entrelacés dans le jeu. La reprise et le pas bas
    # occupent chacun une moitié du même bloc de seize images.
    basics = NAIN.dup
    basics[1,2] = FOULEE
    basics.each_with_index do |frames,i|
      name = ValbrumeEdits::BASICS[i]
      add_dwarf.call(name,frames,boxes: frames.equal?(NAIN[i]) ? ZONES[i] : nil,
                ticks: i==2 ? 1 : 2)
    end
    names = ValbrumeEdits::EXTRA
    extra = [BOND,REPRISE,PAS_BAS,*COUPS,LOURD,*GARDE_NAIN,*ASSAUT,*EXERCICES,BRAISE]
    missing = CYCLES.flatten - (basics+extra).flatten
    raise 'Missing movement' unless names.length==extra.length && missing.empty?
    names.zip(extra).each do |name,frames|
      if ['Uppercut','Diving hammer'].include?(name)
        boxes=forge.fetch(name).fetch('rigs').map.with_index do |rig,k|
          x,y=rig.fetch('hammer').values_at('x','y').map(&:round)
          actif = name=='Uppercut' ? k.between?(8,11) && y.between?(12,18) : k.between?(4,5)
          actif ? {attack:[x-5,y-5,11,11]} : {}
        end
        add_dwarf.call(name,frames,ticks:2,boxes:boxes)
      elsif name=='Dagger thrust' || name=='Low thrust'
        boxes=PORTEES[name=='Dagger thrust' ? 0 : 1].map.with_index do |(x,y),k|
          k.between?(4,5) ? {attack:[x-9,y-2,10,5]} : {}
        end
        add_dwarf.call(name,frames,ticks:2,boxes:boxes)
      else
        add_dwarf.call(name,frames)
      end
    end
    add_dwarf.call('Retreat',GARDE_NAIN.first.reverse)
    add_dwarf.call('Idle',nil,ticks:16)
    add_dwarf.call('Hello',nil,ticks:8)
    VERTS.each_with_index do |frames,i|
      ValbrumeAtlas.add(goblin,%w[Ready Walk Slash Block Hurt Defeat][i],frames,palette: PALETTE,boxes: ZONES[15+i])
    end
    [dwarf,goblin].each_with_index do |actor,i|
      frames=10.times.map { |k| Cabriole.new.pose(k,i==1) }
      if actor==dwarf
        add_dwarf.call('Death tumble',frames,ticks: 2)
      else
        Gobelin.hybride(frames)
        ValbrumeAtlas.add(actor,'Death tumble',frames,palette: PALETTE,ticks: 2)
      end
    end
    ['Ready','Walk','Parry','Impact'].zip([*DEFENSE.values,AMORTI]).each do |name,frames|
      ValbrumeAtlas.add('Sentinel',name,frames,palette: PALETTE)
    end
    require_relative 'foes'
    require_relative 'boss'
  end
end
out = File.expand_path('../out',__dir__)
FileUtils.mkdir_p(out)
edits = JSON.parse(File.read(ValbrumeEdits::PATH)) if File.file?(ValbrumeEdits::PATH)
Atlas.write(File.join(out,'Animations.html'),'Valbrume',edits: edits)
File.write(File.join(out,'skeletons.json'),JSON.generate(ValbrumeAtlas::RIGS))
