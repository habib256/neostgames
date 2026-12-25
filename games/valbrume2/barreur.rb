# Barreur des tests en mer. Il lit l'état du jeu, tient le manche comme un
# joueur et relève toutes les sondes à chaque trame pendant qu'il pilote.
# La trace est celle de la traversée elle-même, sans rejeu.
require_relative '../../sdk/tools/headless'

class Barreur
  attr_reader :trace,:gestes

  # sondes = arguments --probe de neost-headless.
  def initialize(cmd,etat,sondes)
    @io=NgHeadless.new([*cmd,'--load-state',etat,'--probe','v=70:4',*sondes])
    @trace=[]
    @gestes={}
    @manche=nil
  end

  def envoie(ordre) = @io.command(ordre)

  def avance(n)
    n.times do
      envoie('run 1')
      ligne=envoie('observe')
      vue=ligne.scan(/(\w+)=0x(\h+)/).to_h.transform_values(&:hex)
      vue['image']=ligne[/screen=(\h+)/,1]
      @trace << vue
    end
    @trace.last
  end

  def tient(manche)
    return if manche==@manche
    @manche=manche
    @gestes[@trace.size]=manche
    envoie("joy #{manche}")
  end

  # attente = trames avant le premier appui. appui et large = pas de vol
  # avant de pousser la proue, près des côtes et dans l'orage. suite =
  # trames tenues après la réception. Chaque piqué rend un témoin : la même
  # trajectoire depuis le même instant, sans l'appui sur bas.
  def traverse(attente,appui:,suite:,large: 34,queue: 700)
    temoins=[]
    # Surf est un choix explicite à gauche de Sail.
    avance(attente-16)
    tient('04');avance(8)
    tient('00');avance(8)
    tient('81')
    apres=pique=0
    9500.times do
      v=avance(2)
      break if v['Etat']==2
      next if v['Etat']!=1
      ouvert=v['PlanMer']==2
      vol=v['Vol']
      if vol>=(ouvert ? large : appui)
        apres=suite
        # Le troisième tremplin du large demande un bref piqué.
        if ouvert && pique<3 && v['DepartVol']/256%8==4
          temoins << temoin if pique==0
          pique+=1
          tient('82')
        else
          tient('88')
        end
      else
        pique=0 if vol==0
        apres-=2 if apres>0
        # Une impulsion vers le haut avant chaque crête d'appel. Elle se
        # combine à la droite tant que la réception n'est pas finie.
        appel=(100..200).cover?(v['Onde']&255) && vol<2 ? 1 : 0
        # À basse allure l'appel expire avant la crête : relâcher, redonner.
        appel=0 if appel==1 && @manche.hex&1==1 && v['Appel']==0
        tient('8'+(apres>0 && vol<2 ? 8+appel : appel).to_s)
      end
    end
    raise 'Sailor never reached the island' unless v['Etat']==2
    avance(queue)
    temoins
  ensure
    @io.close
  end

  # Un seul appui sur feu pour quitter le titre. Pour chaque rencontre,
  # comparer depuis la même image avec une traversée sans saut.
  def libre(attente)
    avance(attente)
    tient('80')
    avance(12)
    tient('08')
    essais={}
    6600.times do
      v=avance(2)
      return essais if v['Etat']==2
      next unless v['Etat']==1 && v['Vol']<=8
      if v['PlanMer']==2 && (900..960).cover?(v['Onde'])
        type=:storm
      else
        next unless v['AlerteSaut']==31
        type=v['ObstacleType']==0 ? :gold : v['ObstacleType']
        next if type==:gold && essais.key?(type)
      end
      duree=type==:storm ? 152 : 78
      _,sans=temoin('08',duree) unless essais.key?(type)
      # Réagir aux deux indications à l'écran avec 200 ms de retard.
      # Le témoin, lui, garde le même cap sans charger.
      debut=@trace.size
      avance(10)
      tient('88')
      if type==:storm
        avance(20)
      else
        pret=24.times.any?{avance(2)['AlerteSaut']==32}
        raise "No release cue for #{type}" unless pret
        charge=avance(10)
        raise "Lost charge for #{type}" unless charge['ChargeNef']>=8
      end
      tient('08')
      fin=avance(duree-(@trace.size-debut))
      next if essais.key?(type)
      next if type.is_a?(Integer) && sans.last['Heurts']==v['Heurts']
      essais[type]=[v,sans.last,fin,@trace.last(duree).map{|f|f['Vol']}.max]
    end
    raise 'Did not reach the pier with direct steering'
  ensure
    @io.close
  end

  private

  def temoin(manche_temoin='88',duree=160)
    envoie('save 0')
    ici,gestes,manche=@trace.size,@gestes.dup,@manche
    tient(manche_temoin)
    avance(duree)
    [ici,@trace.slice!(ici..)]
  ensure
    envoie('load 0')
    @gestes,@manche=gestes,manche
    envoie("joy #{manche}")
  end
end
