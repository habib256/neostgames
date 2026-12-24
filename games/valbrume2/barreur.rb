# Barreur des tests en mer. Il lit l'état du jeu, tient le manche comme un
# joueur et relève toutes les sondes à chaque trame pendant qu'il pilote.
# La trace est celle de la traversée elle-même, sans rejeu.
class Barreur
  attr_reader :trace,:gestes

  # sondes = arguments --probe de neost-headless.
  def initialize(cmd,etat,sondes)
    @io=IO.popen([*cmd,'--load-state',etat,'--server','--probe','v=70:4',*sondes],'r+',err:File::NULL)
    @trace=[]
    @gestes={}
    @manche=nil
  end

  def envoie(ordre)
    @io.puts(ordre)
    reponse=@io.gets
    raise "Command failed: #{ordre} #{reponse}" unless reponse&.start_with?('ok')
    reponse
  end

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
    v=avance(attente)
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

  private

  def temoin
    envoie('save 0')
    ici,gestes,manche=@trace.size,@gestes.dup,@manche
    tient('88')
    avance(160)
    [ici,@trace.slice!(ici..)]
  ensure
    envoie('load 0')
    @gestes,@manche=gestes,manche
    envoie("joy #{manche}")
  end
end
