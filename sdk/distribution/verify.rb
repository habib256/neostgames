require 'tmpdir'
require_relative 'files'

Dir.mktmpdir('ng-isolated-') do |w|
  SDKFiles.stage(w)
  Dir.chdir(w) do
    # Les tests hôte doivent fonctionner sans chemin de ROM ou d'émulateur.
    system({'NEOST_ROOT'=>nil,'AVEC_C'=>nil},'make','test','test-ngtool','test-disk','ui','menu',exception:true)
    unless ARGV==['--host']
      system({'AVEC_C'=>'1'},'make','c','test-video','test-ui','test-scenes',exception:true)
    end
  end
end
puts 'Isolated SDK verification OK'
