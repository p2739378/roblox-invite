
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local RS=game:GetService("ReplicatedStorage")
local world=workspace:WaitForChild("MovingMayhem")
local cargo=world:WaitForChild("Cargo")
local net=Instance.new("Folder");net.Name="Mayhem";net.Parent=RS
local action=Instance.new("RemoteEvent",net);action.Name="Action"
local notice=Instance.new("RemoteEvent",net);notice.Name="Notice"
local report=Instance.new("RemoteEvent",net);report.Name="Report"
local loaded=Instance.new("Folder",world);loaded.Name="LoadedCargo"
local loadedCount=0
local orderEarnings={}
local orderWorth=0
local orderQuality=0
local settings={SoloSpeed=10,TeamSpeed=15,OrderSeconds=300,StormEvery=65,StormDuration=12,RewardMultiplier=1,FirstOrderGrace=120,BumpDamage=2,BumpMinSpeed=4,BumpCooldown=2}
local pendingSettings={}
local ranges={SoloSpeed={6,20},TeamSpeed={8,24},OrderSeconds={60,900},StormEvery={20,600},StormDuration={3,40},RewardMultiplier={.25,5},FirstOrderGrace={0,300},BumpDamage={0,10},BumpMinSpeed={2,12},BumpCooldown={.5,10}}
-- Live balance updates become active between orders, never mid-carry.
task.spawn(function()
 if game.GameId==0 then return end
 local ok,snapshot=pcall(function() return game:GetService("ConfigService"):GetConfigAsync() end)
 if not ok then return end
 local function refresh()
  for key,bounds in ranges do
   local value=snapshot:GetValue(key)
   if type(value)=="number" and value==value and math.abs(value)<math.huge then
    pendingSettings[key]=math.clamp(value,bounds[1],bounds[2])
   end
  end
 end
 refresh()
 snapshot.UpdateAvailable:Connect(function() snapshot:Refresh();refresh() end)
end)
local states={}
local holding={}
local limits={}
local order=0
local remaining=0
local started=os.clock()
local nextOrder=false
local function tell(p,msg)
 if p then notice:FireClient(p,msg) else notice:FireAllClients(msg) end
end
local function roles(s)
 s.model:SetAttribute("LeaderUserId",s.leader and s.leader.UserId or 0)
 s.model:SetAttribute("LeaderName",s.leader and s.leader.DisplayName or "")
 local helper=""
 for p in s.holders do if p~=s.leader then helper=p.DisplayName end end
 s.model:SetAttribute("HelperName",helper)
end
local function release(player)
 local state=holding[player]
 if not state then return end
 holding[player]=nil;state.holders[player]=nil
 player:SetAttribute("Carrying","")
 if player.Character then
  local hum=player.Character:FindFirstChildOfClass("Humanoid")
  if hum then hum.WalkSpeed=16 end
 end
 local count=0
 for _ in state.holders do count+=1 end
 state.model:SetAttribute("Carriers",count)
 if count==0 then state.leader=nil else
  if state.leader==player then state.leader=next(state.holders) end
 end
 roles(state)
end
local function empty(state)
 local list={}
 for p in state.holders do table.insert(list,p) end
 for _,p in list do release(p) end
end
local function resetItem(state)
 empty(state)
 state.delivered=false;state.angle=0;state.integrity=100;state.lastBump=0;state.wasBlocked=false;state.moveSpeed=0
 state.model:SetAttribute("Blocked",false)
 state.model:SetAttribute("Carriers",0)
 state.contributors={}
 state.model:PivotTo(state.home)
 state.model:SetAttribute("Delivered",false)
 state.model:SetAttribute("Integrity",100)
 state.prompt.Enabled=true
 for _,p in state.model:GetDescendants() do if p:IsA("BasePart") then p.Transparency=0 end end
 state.model:FindFirstChildOfClass("Highlight").Enabled=true
end
for _,model in cargo:GetChildren() do
 local bounds,size=model:GetBoundingBox()
 local s={model=model,holders={},contributors={},leader=nil,angle=0,home=model:GetPivot(),size=size,offset=model:GetPivot():ToObjectSpace(bounds),prompt=model.PrimaryPart.Grab,integrity=100,lastBump=0}
 states[model.Name]=s
 for _,p in model:GetDescendants() do if p:IsA("BasePart") then p.CanCollide=false end end
end
local function grab(player,id)
 local state=states[id]
 local char=player.Character
 local root=char and char:FindFirstChild("HumanoidRootPart")
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 if not state or state.delivered or nextOrder or not root or not hum or hum.Health<=0 then return false end
 if (root.Position-state.model:GetPivot().Position).Magnitude>11 then return false end
 if holding[player]==state then release(player);return true end
 if holding[player] then tell(player,"Сначала отпусти предмет");return false end
 local n=0;for _ in state.holders do n+=1 end
 if n>=2 then tell(player,"У этого предмета уже два грузчика");return false end
 state.holders[player]=true;holding[player]=state
 state.contributors[player]=state.contributors[player] or 0
 if not state.leader then state.leader=player;state.angle=0;state.moveSpeed=0;state.wasBlocked=false end
 player:SetAttribute("Carrying",id);state.model:SetAttribute("Carriers",n+1)
 if (player:GetAttribute("TutorialStep") or 1)<2 then player:SetAttribute("TutorialStep",2) end
 roles(state)
 tell(player,n==0 and "Ты ведёшь. Q / E — поворот; друг поможет нести быстрее" or "Ты помощник! Поворачивай Q / E, пока первый грузчик ведёт")
 return true
end
for id,s in states do s.prompt.Triggered:Connect(function(p) grab(p,id) end) end
local function onAction(player,verb,arg)
 local now=os.clock()
 if now-(limits[player] or 0)<.12 then return end
 limits[player]=now
 if verb=="Grab" and type(arg)=="string" then grab(player,arg)
 elseif verb=="Drop" then release(player)
 elseif verb=="Rotate" and holding[player] and type(arg)=="number" and arg==arg and math.abs(arg)<math.huge then
  local s=holding[player]
  s.angle=(s.angle+math.clamp(arg,-1,1)*math.pi/4)%(math.pi*2)
 elseif verb=="Recover" and holding[player] then
  local s=holding[player]
  if now-(s.lastRecover or 0)<8 then return end
  local previous=s.integrity
  s.lastRecover=now;resetItem(s);s.integrity=math.max(50,previous-15);s.model:SetAttribute("Integrity",s.integrity)
  tell(player,"Предмет возвращён в дом. Прочность −15")
 end
end
action.OnServerEvent:Connect(onAction)
local function onPlayer(p)
 p:SetAttribute("Carrying","")
 p:SetAttribute("TutorialStep",1)
 local stats=Instance.new("Folder",p);stats.Name="leaderstats"
 local cash=Instance.new("IntValue",stats);cash.Name="Cash"
 local deliveries=Instance.new("IntValue",stats);deliveries.Name="Deliveries"
 p.CharacterRemoving:Connect(function() release(p) end)
 p.CharacterAdded:Connect(function(char)
  char:WaitForChild("Humanoid").Died:Connect(function() release(p) end)
 end)
end
Players.PlayerAdded:Connect(onPlayer)
for _,p in Players:GetPlayers() do onPlayer(p) end
Players.PlayerRemoving:Connect(function(p) release(p);limits[p]=nil;for _,s in states do s.contributors[p]=nil end end)
local layoutNames={"ПЕРВЫЙ ПЕРЕЕЗД","УЮТНАЯ ГОСТИНАЯ","БОЛЬШАЯ УБОРКА"}
local layouts={
 {Sofa=Vector3.new(-20,2.1,-14),Box=Vector3.new(-17,1.85,-9),Fridge=Vector3.new(-9,3.5,-25)},
 {Sofa=Vector3.new(-23,2.1,-24),Box=Vector3.new(-9,1.85,-13),Fridge=Vector3.new(-31,3.5,-16)},
 {Sofa=Vector3.new(-20,2.1,-20),Box=Vector3.new(-29,1.85,-27),Fridge=Vector3.new(-9,3.5,-13)}
}
local lastLayout=1
local function beginOrder()
 for key,value in pendingSettings do settings[key]=value end
 table.clear(pendingSettings)
 settings.TeamSpeed=math.max(settings.TeamSpeed,settings.SoloSpeed)
 loaded:ClearAllChildren();loadedCount=0;orderEarnings={};orderWorth=0;orderQuality=0
 order+=1;remaining=3;started=os.clock();nextOrder=false
 local layout=order==1 and 1 or (lastLayout%#layouts+1)
 lastLayout=layout
 for id,s in states do s.home=CFrame.new(layouts[layout][id]);resetItem(s) end
 net:SetAttribute("OrderName",layoutNames[layout]);net:SetAttribute("Layout",layout)
 net:SetAttribute("Order",order);net:SetAttribute("Remaining",remaining);net:SetAttribute("Storm","Calm")
 tell(nil,"Заказ #"..order.." • Доставьте 3 предмета к грузовику!")
end

local function pack(s)
 loadedCount+=1
 local m=Instance.new("Model");m.Name=s.model.Name.."_Packed";m:SetAttribute("ItemId",s.model.Name)
 local pos=Vector3.new(22+((loadedCount-1)%2)*4,3.9,21+math.floor((loadedCount-1)/2)*4)
 local function piece(name,size,color)
  local part=Instance.new("Part");part.Name=name;part.Size=size;part.Position=pos;part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.Color=color;part.Material=Enum.Material.SmoothPlastic;part.Parent=m;return part
 end
 local body=piece("PackedBox",Vector3.new(3,3,3),Color3.fromRGB(199,154,95))
 piece("PackingStrap",Vector3.new(.32,3.08,3.08),Color3.fromRGB(248,216,132))
 local gui=Instance.new("BillboardGui",body);gui.Size=UDim2.fromOffset(130,24);gui.StudsOffset=Vector3.new(0,2.2,0);gui.MaxDistance=45
 local text=Instance.new("TextLabel",gui);text.Size=UDim2.fromScale(1,1);text.BackgroundTransparency=1;text.Font=Enum.Font.GothamBold;text.TextSize=12;text.TextColor3=Color3.fromRGB(255,247,225);text.TextStrokeTransparency=.25;text.Text="✓ "..s.model:GetAttribute("DisplayName")
 m.Parent=loaded
end

local function deliver(s)
 local pos=s.model:GetPivot().Position
 local zone=world.DeliveryZone.Position
 if s.delivered or not next(s.holders) or math.abs(pos.X-zone.X)>6 or math.abs(pos.Z-zone.Z)>5 or math.abs(pos.Y-zone.Y)>12 then return end
 s.delivered=true;s.prompt.Enabled=false
 local reward=math.floor(s.model:GetAttribute("Value")*s.integrity/100*settings.RewardMultiplier)
 for p,seconds in s.contributors do
  if seconds>=2 and p.Parent==Players and p:FindFirstChild("leaderstats") then
   p.leaderstats.Cash.Value+=reward;p.leaderstats.Deliveries.Value+=1
   if (p:GetAttribute("TutorialStep") or 1)<3 then p:SetAttribute("TutorialStep",3) end
   orderEarnings[p]=(orderEarnings[p] or 0)+reward
   tell(p,"✓ "..s.model:GetAttribute("DisplayName").." доставлен! +$"..reward)
  end
 end
 pack(s);orderWorth+=reward;orderQuality+=s.integrity
 empty(s)
 s.model:SetAttribute("Delivered",true);s.model:FindFirstChildOfClass("Highlight").Enabled=false
 for _,p in s.model:GetDescendants() do if p:IsA("BasePart") then p.Transparency=1 end end
 remaining-=1;net:SetAttribute("Remaining",remaining)
 if remaining==0 then
  nextOrder=true
  for _,player in Players:GetPlayers() do
   if (orderEarnings[player] or 0)>0 then player:SetAttribute("TutorialStep",4) end
   report:FireClient(player,{order=order,name=net:GetAttribute("OrderName"),seconds=math.floor(os.clock()-started),quality=math.floor(orderQuality/3+.5),value=orderWorth,earned=orderEarnings[player] or 0,nextIn=8})
  end
  task.delay(8,beginOrder)
 end
end
local accumulator=0
local lastSecond=-1
local function update(dt)
 local elapsed=os.clock()-started
 local stormEvery=math.max(20,settings.StormEvery)
 local stormDuration=math.clamp(settings.StormDuration,3,stormEvery-8)
 local phase=math.max(0,elapsed-(order==1 and settings.FirstOrderGrace or 0))%stormEvery
 local storm=phase>=stormEvery-stormDuration
 local warning=phase>=stormEvery-stormDuration-5 and not storm
 if math.floor(elapsed)~=lastSecond then
  lastSecond=math.floor(elapsed)
  net:SetAttribute("TimeLeft",math.max(0,math.floor(settings.OrderSeconds-elapsed)))
  net:SetAttribute("Storm",storm and "Storm" or warning and "Warning" or "Calm")
 end
 local excluded={cargo}
 for _,p in Players:GetPlayers() do if p.Character then table.insert(excluded,p.Character) end end
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances=excluded;params.RespectCanCollide=true
 local overlap=OverlapParams.new();overlap.FilterType=Enum.RaycastFilterType.Exclude;overlap.FilterDescendantsInstances=excluded;overlap.RespectCanCollide=true
 for _,s in states do
  if s.delivered then continue end
  local count=0
  local invalid={}
  for p in s.holders do
   local char=p.Character;local r=char and char:FindFirstChild("HumanoidRootPart");local h=char and char:FindFirstChildOfClass("Humanoid")
   if not r or not h or h.Health<=0 or (r.Position-s.model:GetPivot().Position).Magnitude>13 then table.insert(invalid,p) else count+=1 end
  end
  for _,p in invalid do release(p) end
  if count==0 or not s.leader then continue end
  local root=s.leader.Character and s.leader.Character:FindFirstChild("HumanoidRootPart")
  if not root then continue end
  for p in s.holders do
   local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
   if h then h.WalkSpeed=count==2 and settings.TeamSpeed or settings.SoloSpeed end
   s.contributors[p]=(s.contributors[p] or 0)+dt
  end
  local forward=Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z)
  if forward.Magnitude<.1 then forward=Vector3.new(0,0,-1) else forward=forward.Unit end
  local goal=root.Position+forward*5
  if storm and goal.Z>0 then goal+=Vector3.new(math.sin(elapsed*2)*1.3,0,0) end
  local ground=workspace:Raycast(Vector3.new(goal.X,20,goal.Z),Vector3.new(0,-45,0),params)
  local y=(ground and ground.Position.Y or .1)+s.size.Y/2-s.offset.Position.Y+.18
  local target=CFrame.lookAt(Vector3.new(goal.X,y,goal.Z),Vector3.new(goal.X,y,goal.Z)+forward)*CFrame.Angles(0,s.angle,0)
  local current=s.model:GetPivot()
  local delta=target.Position-current.Position
  local speed=count==2 and settings.TeamSpeed+1 or settings.SoloSpeed+1
  local distance=math.min(delta.Magnitude,speed*dt)
  local candidate=current:Lerp(target,math.min(1,dt*9))
  if delta.Magnitude>.01 then candidate=CFrame.new(current.Position+delta.Unit*distance)*candidate.Rotation end
  local box=current*s.offset
  local direction=candidate.Position-current.Position
  local hit=direction.Magnitude>.001 and workspace:Blockcast(box,s.size-Vector3.new(.18,.18,.18),direction,params)
  local blocked=hit or #workspace:GetPartBoundsInBox(candidate*s.offset,s.size-Vector3.new(.2,.2,.2),overlap)>0
  s.model:SetAttribute("Blocked",not not blocked)
  if not blocked then
   s.model:PivotTo(candidate)
   s.moveSpeed=direction.Magnitude/math.max(dt,.001)
  else
   local incoming=s.moveSpeed or 0
   if not s.wasBlocked and incoming>=settings.BumpMinSpeed and os.clock()-s.lastBump>=settings.BumpCooldown then
    s.lastBump=os.clock();s.integrity=math.max(50,s.integrity-settings.BumpDamage);s.model:SetAttribute("Integrity",s.integrity)
   end
   s.moveSpeed=0
  end
  s.wasBlocked=not not blocked
  local pos=s.model:GetPivot().Position
  local zone=world.DeliveryZone.Position
  if math.abs(pos.X-zone.X)<6 and math.abs(pos.Z-zone.Z)<5 then deliver(s) end
  if math.abs(pos.X)>85 or math.abs(pos.Z)>70 or pos.Y< -10 then resetItem(s) end
 end
end
beginOrder()
RunService.Heartbeat:Connect(function(dt)
 accumulator+=dt
 if accumulator>=.05 then local step=math.min(accumulator,.1);accumulator=0;update(step) end
end)
-- Studio-only QA uses exactly the same server handlers; never replicated to clients.
if RunService:IsStudio() then
 _G.MayhemQA={grab=grab,action=onAction,states=states,update=update,beginOrder=beginOrder,deliver=deliver,release=release,settings=settings,pendingSettings=pendingSettings}
end
print("Moving Mayhem server ready")
