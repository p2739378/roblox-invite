
local q=_G.MayhemQA
local player=game.Players:GetPlayers()[1]
local root=player.Character:WaitForChild("HumanoidRootPart")
root.Anchored=true
local results={}
local function check(name,condition)
 assert(condition,name)
 table.insert(results,name)
 print("FEEDBACK QA PASS",name)
end
local function run()
 q.pendingSettings.SoloSpeed=12
 check("Config held until next order",q.settings.SoloSpeed==10)
 q.beginOrder()
 check("Config applied between orders",q.settings.SoloSpeed==12)
 q.pendingSettings.SoloSpeed=10;q.beginOrder()
 local sofa=q.states.Sofa
 sofa.model:PivotTo(CFrame.new(-20,2.1,-14))
 root.CFrame=CFrame.lookAt(Vector3.new(-20,3.4,-6),Vector3.new(-20,3.4,4))
 check("Grab for impact test",q.grab(player,"Sofa"))
 task.wait(2)
 check("Wall detected",sofa.model:GetAttribute("Blocked")==true)
 local afterImpact=sofa.integrity
 check("Single impact damage bounded",afterImpact>=98)
 task.wait(4.3)
 check("Resting against wall causes no repeated damage",sofa.integrity==afterImpact)
 q.release(player)
 for _,id in {"Box","Sofa","Fridge"} do
  local s=q.states[id];local pos=s.model:GetPivot().Position
  root.CFrame=CFrame.lookAt(Vector3.new(pos.X,3.4,pos.Z-4),Vector3.new(pos.X,3.4,pos.Z))
  check("Grab "..id,q.grab(player,id))
  task.wait(2.2)
  root.CFrame=CFrame.new(24,4,43)
  s.model:PivotTo(CFrame.new(24,3,48))
  q.deliver(s)
  check("Delivered "..id,s.delivered)
  local count=#workspace.MovingMayhem.LoadedCargo:GetChildren()
  local cash=player.leaderstats.Cash.Value
  q.deliver(s)
  check("No duplicate packing/reward "..id,#workspace.MovingMayhem.LoadedCargo:GetChildren()==count and player.leaderstats.Cash.Value==cash)
 end
 check("Three visible packed loads",#workspace.MovingMayhem.LoadedCargo:GetChildren()==3)
 print("REPORT QA VISIBLE NOW")
 task.wait(9)
 check("Packed loads cleared next order",#workspace.MovingMayhem.LoadedCargo:GetChildren()==0)
 check("Next order active",game.ReplicatedStorage.Mayhem:GetAttribute("Remaining")==3)
 return results
end
local ok,result=xpcall(run,debug.traceback)
root.Anchored=false;root.CFrame=CFrame.new(-15,4,4)
game.ReplicatedStorage.Mayhem:SetAttribute("FeedbackQAResult",game:GetService("HttpService"):JSONEncode({ok=ok,result=result}))
print("FEEDBACK QA FINISHED",ok)

