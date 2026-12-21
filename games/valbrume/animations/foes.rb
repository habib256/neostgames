require_relative '../raid/generators/marins'
require_relative '../raid/generators/monstres'

# Séquences de présentation à partir des poses du port et du Creuset.
module Bestiary
  PORT = %w[001 112 223 246 467 677 777 012 133 362 211 422 642 753 775 752]
  MINES = %w[001 112 223 335 546 665 777 710 762 362 211 422 642 753 775 741]

  # Les monstres ne changent pas de pose en vol. Rejouer leur trajectoire
  # (chute.rb et silhouettes.i) pour montrer le recul et la chute dans le vide.
  def self.fall(pose)
    (0...44).step(2).map do |n|
      t = [n-3, 0].max
      y = 40 - 5*t + (t*t*0.163).round
      frame = Array.new(108) { Array.new(96, -1) }
      pose.l.each_with_index do |row, j|
        frame[y+j][n, row.size] = row if y+j < frame.size
      end
      frame.instance_variable_set(:@hybrid_engine, pose.instance_variable_get(:@hybrid_engine))
      points = pose.instance_variable_get(:@hybrid_points).transform_values do |p|
        p.merge('x'=>p.fetch('x')+n, 'y'=>p.fetch('y')+y)
      end
      frame.instance_variable_set(:@hybrid_points, points)
      frame
    end.take_while { |frame| frame.any? { |row| row.max >= 0 } }
  end

  bank = Marin.hybrid
  pirate, crab = bank[0...-7], bank.last(7)
  ValbrumeAtlas.add('Pirate', 'Thrust', pirate.values_at(4,4,16,16,6,7,9,13), palette: PORT, ticks: 4)
  ValbrumeAtlas.add('Pirate', 'Captain guard', pirate.values_at(10,14,10,15), palette: PORT, ticks: 8)
  sailor, shell = Marin.falls.each_slice(5).to_a
  mines = Monstre::SPECIES.zip(Monstre.hybrid.each_slice(8)).to_h
  # TableMarins de dessin.i, puis index des deux cabrioles de marins.rb.
  [
    ['Pirate', pirate, 'Cutlass', [4,4,5,5,6,7,9,13], sailor, [0,4,1,1,2,2,3,3,4,4]],
    ['Crab', crab, 'Pincer', [2,2,3,3,4,4,5,0], shell, [0,0,0,0,1,1,2,2,3,3]]
  ].each do |actor, poses, attack, strike, fall, tumble|
    ValbrumeAtlas.add(actor, 'Walk', poses.take(actor == 'Pirate' ? 4 : 2), palette: PORT, ticks: 4)
    ValbrumeAtlas.add(actor, attack, poses.values_at(*strike), palette: PORT, ticks: 4)
    ValbrumeAtlas.add(actor, 'Hurt', actor == 'Pirate' ? poses.values_at(11,12,13) : poses.values_at(6,6,0), palette: PORT, ticks: 4)
    frames = fall.values_at(*tumble)
    ValbrumeAtlas.add(actor, 'Death', frames, palette: PORT, ticks: 2)
  end

  [
    ['Kobold', :kobold, 'Low strike', 'Dodge', 2],
    ['Renegade dwarf', :renegat, 'Bash', 'Block', 4],
    ['Bat', :vampire, 'Bite', 'Dive', 4],
    ['Salamander', :salamandre, 'Spit fire', 'Retreat', 4],
    ['Stone golem', :golem, 'Smash', 'Crack', 8],
    ['Bombardier', :artificier, 'Throw bomb', 'Retreat', 4]
  ].each do |actor, type, attack, special, ticks|
    poses = mines.fetch(type)
    step = type == :golem ? [0,1,2,1] : [0,1,2,3]
    ValbrumeAtlas.add(actor, type == :vampire ? 'Fly' : 'Walk', poses.values_at(*step), palette: MINES, ticks: ticks)
    ValbrumeAtlas.add(actor, attack, poses.values_at(0,4,4,5,0), palette: MINES, ticks: 5)
    extra = type == :golem ? [0,3,7] : [0,7,7,0]
    ValbrumeAtlas.add(actor, special, poses.values_at(*extra), palette: MINES, ticks: 6)
    ValbrumeAtlas.add(actor, 'Hurt', poses.values_at(0,6,6,0), palette: MINES, ticks: 3)
    ValbrumeAtlas.add(actor, 'Death', fall(poses[6]), palette: MINES, ticks: 2)
  end
end
