# Rejouer le dessin sur une toile privée pour relever les points utilisés
# par les générateurs. Aucune instrumentation dans les banques du jeu.
module Anchors
  module Trace
    attr_reader :segments, :head, :hammer

    def membre(x,y,u,v,r,c)
      if c.zero? && (r==3 || (r==2 && @hausse))
        (@segments ||= []) << [[x,y+(@hausse||0)],[u,v+(@hausse||0)]]
      end
      super
    end

    def visage(x,y,*)
      @head = [x+2,y-6+(@hausse||0)]
      super
    end

    def marteau(x,y,u,v)
      @hammer = [u,v+(@hausse||0)]
      super
    end
  end

  COMBAT = %w[Swing Block Hurt Guard]
  ATTACK = ['Low sweep','Uppercut','Overhead']
  STEP = ['Guard step','Shoulder rush','Back dodge','Low dodge','Feint','Crouch walk']

  def self.points(action,k)
    case action
    when 'Walk','Run'
      t = (k.even? ? Forgeron : DemiPas).new.extend(Trace)
      t.public_send(k.even? ? :pose : :intermediaire, action=='Run' ? 2 : 1, k/2)
    when 'Forge'
      t = Forgeron.new.extend(Trace).pose(0,k)
    when *COMBAT
      t = Forgeron.new.extend(Trace).combat(COMBAT.index(action),k)
    when *ATTACK
      t = FrappeSalle.new.extend(Trace).dessine(ATTACK.index(action),k)
    when 'Charged smash'
      t = FrappeSalle.new.extend(Trace).charge(k)
    when 'Death tumble'
      t = Cabriole.new.extend(Trace).pose(k,false)
    when 'Battle jump'
      key,dy = Sauteur::ELAN[k]
      return shifted(Sauteur.new.extend(Trace).bond(k),key,0,dy,0)
    when 'Retreat'
      return points('Guard step',7-k)
    when *STEP
      i = STEP.index(action)
      key,dx,dy,lean = GardeNain::PAS_GARDE[i][k]
      return shifted(GardeNain.new.extend(Trace).garde_salle(i,k),key,dx,dy,lean)
    else
      return nil
    end
    s = t.segments
    # Le dernier bras dessiné est au premier plan. Pendant la marche il
    # se balance indépendamment de la main qui porte le marteau.
    arm = s.last(2)
    near = action=='Death tumble' ? 4 : 2
    # La cabriole ouvre les mains. Le point de l'arme suit l'autre main.
    [s[0][0],arm[0][0],t.head,arm[0][1],arm[1][1],t.hammer || s[3][1],
     s[near][1],s[near+1][1],s[0][1],s[1][1]]
  end

  # Certaines poses reprennent un buste de la garde avec une translation
  # horizontale par ligne et deux jambes redessinées.
  def self.shifted(t,key,dx,dy,lean)
    base = points('Guard',key)
    return base unless t.respond_to?(:segments) && t.segments
    by = Forgeron::GARDE[key][1]
    upper = base.take(6).map do |x,y|
      [x+dx+(lean*[(by-y)/10.0,1].min).round, y+dy]
    end
    upper + t.segments.values_at(2,3,0,1).map(&:last)
  end
end
