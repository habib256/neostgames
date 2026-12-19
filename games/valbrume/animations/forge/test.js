const assert=require('node:assert/strict')
const Rig=require('../../../../sdk/tools/rig/engine')
const Raster=require('../../../../sdk/tools/rig/raster')
const asset=require('./dwarf'),art=require('./art')
const m=asset.model
const close=(a,b)=>assert.ok(Math.abs(a-b)<1e-8,a+' != '+b)
Rig.validate({version:1,actor:asset.name,clips:asset.clips},asset)
for(const [action,c] of Object.entries(asset.clips)){
  const frames=new Set()
  for(let k=0;k<c.n;k++){
    const p=Rig.solve(Rig.sample(c,k),m)
    for(const d of Object.values(p.miss))close(d,0)
    const bone=(a,b,n)=>close(Rig.length(Rig.diff(p[a],p[b])),n)
    bone('hips','torso',m.spine);bone('torso','head',m.neck);bone('grip','hammer',m.weapon)
    if(action==='Walk'||action==='Run'){
      assert.deepEqual(p.grip,Rig.add(p.hips,Rig.vec(...m.mount)))
      assert.ok(p.hammer.z<p.backShoulder.z)
    }else assert.deepEqual(p.grip,p.hand)
    for(const [a,b,d,e,f,g] of [['shoulder','elbow','hand','hip','knee','foot'],
      ['backShoulder','backElbow','backHand','backHip','backKnee','backFoot']]){
      bone(a,b,m.arm[0]);bone(b,d,m.arm[1]);bone(e,f,m.leg[0]);bone(f,g,m.leg[1])
    }
    if(action==='Run'){
      const boot=k<16?p.foot:p.backFoot
      if(k%16<=10){
        close(boot.x+2*(k%16),k<16?41:37);close(boot.y,40)
      }else assert.ok(p.foot.y<40&&p.backFoot.y<40)
    }else if(action==='Walk'){
      const boot=k<16?p.foot:p.backFoot
      close(boot.x+k%16,37);close(boot.y,40)
    }else{
      close(p.foot.x,36);close(p.backFoot.x,20);close(p.foot.y,40);close(p.backFoot.y,40)
    }
    if(action==='Charged smash'&&k>=8&&k<12){
      const [x,y]=[[49,11],[52,22],[52,36],[51,38]][k-8]
      assert.deepEqual([Math.round(p.hammer.x),Math.round(p.hammer.y)],[x,y])
    }
    const g=new Raster(64,48)
    art.draw(g,p)
    assert.equal(g.clipped,0)
    if(action==='Walk'||action==='Run'){
      // Vérifier le sprite final. Les bottes posées doivent toucher le sol
      // sur leur largeur utile, sans aucun pixel enterré ou appui en vol.
      const pixels=g.indexed(),ground=pixels.slice(43*64,44*64)
      assert.match(pixels.slice(44*64),/^\.+$/)
      const planted=['foot','backFoot'].filter(id=>Rig.contact(c,k,id))
      if(!planted.length)assert.match(ground,/^\.+$/)
      for(const id of planted){
        const x=Math.round(p[id].x)
        assert.equal(ground.slice(x-3,x+6),'000000000')
      }
    }
    assert.match(g.indexed(),/^[.0-9ab]{3072}$/)
    frames.add(g.indexed())
  }
  console.log(action+' · '+frames.size+' distinct sprites / '+c.n+' frames')
  assert.ok(frames.size>=c.n/2)
}
const g=new Raster(1,1)
g.layer(3);g.pixel(0,0,0);g.layer(-1);g.pixel(0,0,5)
assert.equal(g.indexed(),'0')
for(const goal of [Rig.vec(0,0),Rig.vec(100,50),Rig.vec(0,0,7)]){
  const chain=Rig.ik(Rig.vec(0,0),goal,7,5,45)
  close(Rig.length(chain.joint),7);close(Rig.length(Rig.diff(chain.joint,chain.end)),5)
}

// Une partie du manche passe derrière une surface et l'autre devant.
const depth=new Raster(10,2)
depth.segment({x:1,y:1,z:-4},{x:9,y:1,z:4})
depth.line(1,1,9,1,6);depth.layer(0);depth.line(1,1,9,1,7)
assert.equal(depth.indexed().slice(10),'.777776666')
const loop={n:8,keys:{0:{angle:170,ease:'flow'},4:{angle:-170,ease:'flow'}}}
close(Rig.sample(loop,2).angle,180)
close(Rig.sample(loop,6).angle,-180)
const old={version:1,actor:asset.name,clips:structuredClone(asset.clips)}
delete old.clips.Run
for(const t of Object.values(old.clips.Guard.keys)){delete t.tilt;delete t.backTilt;delete t.stowed}
Rig.load(old,asset)
assert.equal(old.clips.Guard.keys[0].stowed,0)
assert.equal(old.clips.Run.n,32)
for(const name of ['Walk','Run']){
  const c=asset.clips[name],at=k=>Rig.solve(Rig.sample(c,k),m)
  // Contact, compression, puis poussée. Le raccord de boucle reste continu.
  assert.ok(at(4).hips.y>at(0).hips.y&&at(12).hips.y<at(0).hips.y)
  assert.ok(Rig.length(Rig.diff(at(31).hand,at(0).hand))<3)
  // Un genou ne doit jamais atteindre le niveau du talon. Vérifier
  // aussi la continuité sur les images intercalées et au raccord.
  for(let k=0;k<c.n;k++){
    const p=at(k),q=at(k+1)
    for(const id of ['knee','backKnee']){
      assert.ok(Math.round(p[id].y)<=35)
      assert.ok(Rig.length(Rig.diff(p[id],q[id]))<3.2)
    }
    assert.ok(Rig.length(Rig.diff(p.head,q.head))<1.5)
  }
  assert.ok(at(16).hand.x-at(0).hand.x>=17)
  assert.ok(at(0).hand.x<at(16).hand.x&&at(0).backHand.x>at(16).backHand.x)
}
assert.equal(old.clips.Guard.keys[0].tilt,0)
const walk=old.clips.Walk
walk.keys[2].foot[0]=0
close(Rig.sample(walk,2).foot[0],35)
walk.locked=false
close(Rig.sample(walk,2).foot[0],0)
assert.equal(Rig.duration(old.clips['Charged smash'],9),1)
old.clips.Run.durations=[0]
assert.throws(()=>Rig.validate(old,asset))
