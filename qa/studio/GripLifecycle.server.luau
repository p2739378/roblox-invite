
local q=_G.MayhemQA
local p=game.Players:GetPlayers()[1]
local root=p.Character:WaitForChild("HumanoidRootPart")
local net=game.ReplicatedStorage.Mayhem
root.Anchored=true
local function near(s)
 local pos=s.model:GetPivot().Position
 root.CFrame=CFrame.lookAt(Vector3.new(pos.X,3.4,pos.Z-4),Vector3.new(pos.X,3.4,pos.Z))
end
local function stage(name)net:SetAttribute("GripQAStage",name);task.wait(1)end
local function run()
 assert(p:GetAttribute("TutorialStep")==1,"Initial tutorial")
 local box=q.states.Box;near(box);assert(q.grab(p,"Box"))
 stage("held")
 q.release(p);stage("released")
 for i=1,10 do near(box);assert(q.grab(p,"Box"));task.wait(.15);q.release(p);task.wait(.15) end
 stage("cycles")
 for i,id in {"Box","Sofa","Fridge"} do
  local s=q.states[id];near(s);assert(q.grab(p,id));task.wait(2.2)
  root.CFrame=CFrame.new(24,4,43);s.model:PivotTo(CFrame.new(24,3,48));q.deliver(s)
  assert(s.delivered,id.." delivery")
  if i==1 then assert(p:GetAttribute("TutorialStep")==3);stage("delivered") end
 end
 assert(p:GetAttribute("TutorialStep")==4,"Order tutorial")
 stage("completed")
 task.wait(8)
 local s=q.states.Box;near(s);assert(q.grab(p,"Box"));task.wait(.5)
 p.Character.Humanoid.Health=0;task.wait(.5)
 assert(p:GetAttribute("Carrying")=="" and s.model:GetAttribute("Carriers")==0,"Death releases cargo")
 stage("death")
 return "Tutorial 1-4, repeated grabs, delivery and death cleanup passed"
end
local ok,result=xpcall(run,debug.traceback)
if root.Parent then root.Anchored=false end
net:SetAttribute("GripServerQA",game:GetService("HttpService"):JSONEncode({ok=ok,result=result}))
print("GRIP/TUTORIAL QA",ok,result)

