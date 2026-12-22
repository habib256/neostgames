require 'tmpdir'
require_relative '../examples/ui/menu'
require_relative 'probe'

Dir.mktmpdir do |w|
  item = {kind: :action,id:1,label:'PLAY',x:10,y:30}
  [[item]*2,[item]*17,[item.merge(id:0)],[item.merge(y:193)],[item.merge(kind: :other)],
   [item.merge(label:' ')],[item.merge(x:318)],[item.merge(kind: :choice,choices:['A'])],
   [item.merge(kind: :slider,max:16)],[item.merge(kind: :slider,max:2,initial:3)]].each do |bad|
    begin
      NgUI.menu(title:'TEST',items:bad)
    rescue ArgumentError
      next
    end
    raise "Accepted #{bad.inspect}"
  end
  File.binwrite("#{w}/settings",coast_pages.first)
  File.binwrite("#{w}/scenes",coast_pages.last)
  File.binwrite("#{w}/empty",NgUI.menu(title:'EMPTY',items:[]))
  File.binwrite("#{w}/blocked",NgUI.menu(title:'BLOCKED',items:[item.merge(state: :hidden),
    item.merge(id:2,state: :locked,y:50)]))
  File.write("#{w}/test.s",File.read('tests/menu.s'))
  probe(w,%w[Direct Replayed],155) do |m,t|
    raise 'Missing menu playback' unless t['Direct'].size==1 && t['Replayed'].size==1
    puts "#{m}: NGM1 pages, input edges, NGR1, bounds and stable rankings OK"
  end
end
