
local q=_G.MayhemQA
local p=game.Players:GetPlayers()[1]
local root=p.Character:WaitForChild("HumanoidRootPart")
root.Anchored=true
local results={}
local function run()
 local function move(x,z)
  local from=root.Position;local goal=Vector3.new(x,3.4,z-5)
  local count=math.max(1,math.ceil((goal-from).Magnitude/.55))
  for i=1,count do local pos=from:Lerp(goal,i/count);root.CFrame=CFrame.lookAt(pos,pos+Vector3.new(0,0,1));task.wait(.065) end
  task.wait(1.2)
 end
 local net=game.ReplicatedStorage.Mayhem
 assert(net:GetAttribute("Storm")=="Calm","First order should start calm")
 for round=1,3 do
  local layout=net:GetAttribute("Layout")
  for _,id in {"Sofa","Box","Fridge"} do
   local s=q.states[id];local pos=s.model:GetPivot().Position
   root.CFrame=CFrame.lookAt(Vector3.new(pos.X,3.4,pos.Z-5),Vector3.new(pos.X,3.4,pos.Z))
   assert(q.grab(p,id),"Grab "..id)
   assert(s.model:GetAttribute("LeaderUserId")==p.UserId,"Leader role missing")
   if id=="Sofa" then s.angle=math.pi/2 end
   move(-20,pos.Z);move(-20,4)
   assert(s.model:GetPivot().Position.Z>0,"Door route "..id.." layout "..layout)
   move(-20,48);move(24,48)
   assert(s.delivered,"Delivery "..id.." layout "..layout)
   table.insert(results,"layout "..layout.." / "..id)
   print("LAYOUT QA PASSED",layout,id)
  end
  assert(net:GetAttribute("Remaining")==0,"Round completion")
  if round<3 then task.wait(9);assert(net:GetAttribute("Layout")~=layout,"Layout did not change") end
 end
 return "9 furniture routes through 3 layouts completed"
end
local ok,result=xpcall(run,debug.traceback)
if root.Parent then root.Anchored=false;root.CFrame=CFrame.new(-15,4,4) end
game.ReplicatedStorage.Mayhem:SetAttribute("LayoutQAResult",game:GetService("HttpService"):JSONEncode({ok=ok,result=result,completed=results}))
print("LAYOUT QA FINISHED",ok,result)

