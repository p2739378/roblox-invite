
local RunService=game:GetService("RunService")
local ST=game:GetService("StudioTestService")
if not RunService:IsStudio() or ST:GetTestArgs()~="MovingMayhemPairQA" then return end
local function run()
 local Players=game:GetService("Players")
 local deadline=os.clock()+35
 repeat task.wait(.1) until (#Players:GetPlayers()>=2 and _G.MayhemQA) or os.clock()>deadline
 assert(#Players:GetPlayers()==2,"Expected two real simulated clients")
 local list=Players:GetPlayers();table.sort(list,function(a,b)return a.Name<b.Name end)
 local a,b=list[1],list[2]
 for _,p in list do
  while (not p.Character or not p.Character:FindFirstChild("HumanoidRootPart")) and os.clock()<deadline do task.wait(.1) end
  assert(p.Character and p.Character:FindFirstChild("HumanoidRootPart"),"Character timeout")
 end
 local q=_G.MayhemQA
 local net=game.ReplicatedStorage:WaitForChild("Mayhem")
 local probe=Instance.new("RemoteEvent",net);probe.Name="QAProbe"
 local replies={}
 probe.OnServerEvent:Connect(function(p,values) replies[p]=values end)
 local sofa=q.states.Sofa
 local home=sofa.model:GetPivot().Position
 for i,p in list do
  local root=p.Character.HumanoidRootPart;root.Anchored=true
  local pos=Vector3.new(home.X+(i==1 and -2 or 2),3.4,home.Z-4)
  root.CFrame=CFrame.lookAt(pos,pos+Vector3.new(0,0,1))
 end
 assert(q.grab(a,"Sofa"),"Leader grab")
 assert(q.grab(b,"Sofa"),"Helper grab")
 task.wait(.5)
 assert(sofa.model:GetAttribute("Carriers")==2,"Both holders recorded")
 assert(a.Character.Humanoid.WalkSpeed==15 and b.Character.Humanoid.WalkSpeed==15,"Team speed")
 local clientDeadline=os.clock()+12
 repeat
  probe:FireAllClients("Inspect")
  task.wait(.4)
 until (replies[a] and replies[b]) or os.clock()>clientDeadline
 for _,p in list do
  local r=replies[p]
  assert(r and r.holders==2 and r.carrying=="Sofa" and r.hud,"Client replication/HUD "..p.Name)
 end
 q.release(a);task.wait(.3)
 assert(sofa.leader==b,"Leader handoff")
 assert(b:GetAttribute("Carrying")=="Sofa","Helper retained hold")
 assert(b.Character.Humanoid.WalkSpeed==10,"Solo speed restored")
 b.Character.Humanoid.Health=0;task.wait(.5)
 assert(sofa.model:GetAttribute("Carriers")==0 and not sofa.leader,"Death clears holders")
 assert(b:GetAttribute("Carrying")=="","Death clears attribute")
 for _,p in list do if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then p.Character.HumanoidRootPart.Anchored=false end end
 return "PASS: 2 clients, joint grab, team speed, replicated state/HUD, leader handoff, solo speed, death cleanup"
end
local ok,result=xpcall(run,debug.traceback)
print("PAIR QA",ok,result)
ST:EndTest({ok=ok,result=tostring(result)})
