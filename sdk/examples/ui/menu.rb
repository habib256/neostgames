require_relative '../../tools/menu'
require_relative '../../tools/ui'

def coast_pages
  settings = [
    {kind: :action,id:1,label:'PLAY',x:48,y:44},
    {kind: :action,id:2,label:'SELECT SCENE',x:48,y:64},
    {kind: :choice,id:3,label:'TEXT SPEED',x:48,y:88,choices:%w[NORMAL FAST]},
    {kind: :slider,id:4,label:'HOLD TIME',x:48,y:108,max:5,initial:2},
    {kind: :choice,id:5,label:'STE COLORS',x:48,y:128,choices:%w[OFF ON],state: :ste},
    {kind: :action,id:6,label:'EXIT',x:48,y:160}
  ]
  scenes = NgUI::CLASSIC_WIPES.each_with_index.map do |pattern,i|
    {kind: :action,id:10+i,label:"0#{i+1} / #{pattern.to_s.upcase}",x:108,y:42+i*19}
  end
  scenes << {kind: :action,id:20,label:'BACK',x:108,y:166}
  [NgUI.menu(title:'COASTAL RADIO / SETTINGS',items:settings),
   NgUI.menu(title:'COASTAL RADIO / SELECT SCENE',items:scenes)]
end
