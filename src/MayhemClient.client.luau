
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local CAS=game:GetService("ContextActionService")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local touch=UIS.TouchEnabled
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
local net=RS:WaitForChild("Mayhem")
local world=workspace:WaitForChild("MovingMayhem")
local cargo=world:WaitForChild("Cargo")
local tutorialTarget=nil
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)
local gui=Instance.new("ScreenGui");gui.Name="MayhemHUD";gui.ResetOnSpawn=false;gui.DisplayOrder=10;gui.IgnoreGuiInset=false;gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;gui.Parent=player:WaitForChild("PlayerGui")
local ink=Color3.fromRGB(25,47,58)
local cream=Color3.fromRGB(255,247,225)
local yellow=Color3.fromRGB(255,208,78)
local mint=Color3.fromRGB(113,239,188)
local function corner(o,r) local c=Instance.new("UICorner",o);c.CornerRadius=UDim.new(0,r or 14) end
local function frame(name,size,pos,color,parent)
 local f=Instance.new("Frame");f.Name=name;f.Size=size;f.Position=pos;f.BackgroundColor3=color;f.BorderSizePixel=0;f.Parent=parent or gui;corner(f);return f
end
local function label(parent,text,size,pos,font,color)
 local l=Instance.new("TextLabel");l.Size=size;l.Position=pos;l.BackgroundTransparency=1;l.Font=font or Enum.Font.GothamBold;l.TextColor3=color or cream;l.Text=text;l.TextSize=16;l.TextXAlignment=Enum.TextXAlignment.Left;l.Parent=parent;return l
end
local top=frame("Top",UDim2.new(1,-28,0,67),UDim2.fromOffset(14,12),ink)
local logo=label(top,"MOVING MAYHEM",UDim2.new(.61,0,0,26),UDim2.fromOffset(16,9),Enum.Font.GothamBlack,yellow);logo.TextSize=22
local subtitle=label(top,"НЕ УРОНИ ДИВАН!  /  ПЕРВЫЙ РАБОЧИЙ ДЕНЬ",UDim2.new(.65,0,0,18),UDim2.fromOffset(17,39));subtitle.TextSize=10
local confirmation=Instance.new("Sound");confirmation.Name="MayhemDelivery";confirmation.SoundId="rbxasset://sounds/electronicpingshort.wav";confirmation.Volume=.12;confirmation.PlaybackSpeed=1.2;confirmation.Parent=game.SoundService
local muted=false
local soundButton=Instance.new("TextButton",top);soundButton.Name="SoundToggle";soundButton.Size=UDim2.fromOffset(44,44);soundButton.Position=UDim2.new(.7,-52,0,11);soundButton.BackgroundColor3=Color3.fromRGB(54,79,88);soundButton.BorderSizePixel=0;soundButton.Font=Enum.Font.GothamBold;soundButton.TextSize=9;soundButton.TextColor3=mint;soundButton.Text="ЗВУК";corner(soundButton,8)
soundButton.Activated:Connect(function()
 muted=not muted;confirmation.Volume=muted and 0 or .12
 soundButton.Text=muted and "ТИХО" or "ЗВУК";soundButton.TextColor3=muted and cream or mint
end)
local cash=label(top,"$0",UDim2.new(.3,-14,0,32),UDim2.new(.7,0,0,16),Enum.Font.GothamBlack,mint);cash.TextXAlignment=Enum.TextXAlignment.Right;cash.TextSize=27
local objective=frame("Order",UDim2.fromOffset(252,126),UDim2.fromOffset(14,88),ink);objective.BackgroundTransparency=.08
local orderLabel=label(objective,"ЗАКАЗ 01",UDim2.new(1,-24,0,24),UDim2.fromOffset(12,9),Enum.Font.GothamBlack,yellow)
local progress=label(objective,"0 / 3 ДОСТАВЛЕНО",UDim2.new(1,-24,0,25),UDim2.fromOffset(12,35));progress.TextSize=20
local hint=label(objective,"Забери мебель из жёлтого дома.\nДонеси до мятной зоны у машины.",UDim2.new(1,-24,0,36),UDim2.fromOffset(12,65),Enum.Font.Gotham);hint.TextSize=12
local bar=frame("Track",UDim2.new(1,-24,0,5),UDim2.fromOffset(12,111),Color3.fromRGB(61,84,91),objective)
local fill=frame("Fill",UDim2.fromScale(0,1),UDim2.fromScale(0,0),mint,bar)
local weather=frame("Weather",UDim2.fromOffset(180,35),UDim2.new(1,-194,0,88),ink)
local weatherText=label(weather,"☀ ТИХАЯ СМЕНА",UDim2.new(1,-16,1,0),UDim2.fromOffset(8,0));weatherText.TextSize=12;weatherText.TextXAlignment=Enum.TextXAlignment.Center
local toast=frame("Toast",UDim2.new(.76,0,0,60),UDim2.new(.12,0,.65,0),yellow);toast.Visible=false
local toastLabel=label(toast,"",UDim2.new(1,-24,1,-8),UDim2.fromOffset(12,4),Enum.Font.GothamBold,ink);toastLabel.TextWrapped=true;toastLabel.TextXAlignment=Enum.TextXAlignment.Center;toastLabel.TextSize=15
local bottom=frame("Controls",UDim2.new(1,-28,0,88),UDim2.new(0,14,1,-102),ink)
local status=label(bottom,"Подойди к мебели и возьми её",UDim2.new(1,-24,0,25),UDim2.fromOffset(12,5));status.TextSize=14
local buttons=Instance.new("Frame",bottom);buttons.Size=UDim2.new(1,-16,0,44);buttons.Position=UDim2.fromOffset(8,36);buttons.BackgroundTransparency=1
local layout=Instance.new("UIListLayout",buttons);layout.FillDirection=Enum.FillDirection.Horizontal;layout.Padding=UDim.new(0,6);layout.SortOrder=Enum.SortOrder.LayoutOrder
local buttonOrder=0
local function button(name,text,fn,color)
 buttonOrder+=1
 local b=Instance.new("TextButton",buttons);b.Name=name;b.LayoutOrder=buttonOrder;b.Size=UDim2.new(.25,-5,1,0);b.BackgroundColor3=color or Color3.fromRGB(54,79,88);b.TextColor3=cream;b.Text=text;b.Font=Enum.Font.GothamBold;b.TextSize=12;b.AutoButtonColor=true;b.BorderSizePixel=0;corner(b,9);b.Activated:Connect(fn);return b
end
local nearest=nil
local function primary()
 if (player:GetAttribute("Carrying") or "")~="" then net.Action:FireServer("Drop") elseif nearest then net.Action:FireServer("Grab",nearest.Name) end
end
local grabButton=button("Grab","F · ВЗЯТЬ",primary,Color3.fromRGB(43,137,112))
button("Left",touch and "ЛЕВО" or "Q · ЛЕВО",function() net.Action:FireServer("Rotate",-1) end)
button("Right",touch and "ПРАВО" or "E · ПРАВО",function() net.Action:FireServer("Rotate",1) end)
local recoverButton
local recoverUntil=0
local function recover()
 if (player:GetAttribute("Carrying") or "")=="" then return end
 local now=os.clock()
 if now<recoverUntil then
  recoverUntil=0
  recoverButton.Text=touch and "В ДОМ" or "R · В ДОМ"
  recoverButton.BackgroundColor3=Color3.fromRGB(54,79,88)
  net.Action:FireServer("Recover")
 else
  recoverUntil=now+3
  recoverButton.Text="ЕЩЁ РАЗ: −15%"
  recoverButton.BackgroundColor3=Color3.fromRGB(166,91,58)
  local deadline=recoverUntil
  task.delay(3,function()
   if recoverUntil==deadline then recoverUntil=0;recoverButton.Text=touch and "В ДОМ" or "R · В ДОМ";recoverButton.BackgroundColor3=Color3.fromRGB(54,79,88) end
  end)
 end
end
recoverButton=button("Recover",touch and "В ДОМ" or "R · В ДОМ",recover)
local function bind(name,key,fn)
 CAS:BindAction(name,function(_,state)
  if state==Enum.UserInputState.Begin then fn() end
  return Enum.ContextActionResult.Sink
 end,false,key)
end
bind("MayhemGrab",Enum.KeyCode.F,primary)
bind("MayhemLeft",Enum.KeyCode.Q,function() net.Action:FireServer("Rotate",-1) end)
bind("MayhemRight",Enum.KeyCode.E,function() net.Action:FireServer("Rotate",1) end)
bind("MayhemRecover",Enum.KeyCode.R,recover)
-- E is reserved for rotation; furniture prompts use G to avoid conflicts.
local function attach(model)
 local root=model:WaitForChild("Body")
 root:WaitForChild("Grab").KeyboardKeyCode=Enum.KeyCode.G
 local bb=Instance.new("BillboardGui");bb.Name="CargoLabel";bb.Size=UDim2.fromOffset(180,52);bb.StudsOffset=Vector3.new(0,4.6,0);bb.AlwaysOnTop=false;bb.MaxDistance=65;bb.Adornee=root;bb.Parent=model
 local title=label(bb,model:GetAttribute("DisplayName"),UDim2.new(1,0,0,25),UDim2.fromOffset(0,0),Enum.Font.GothamBlack,cream);title.TextXAlignment=Enum.TextXAlignment.Center;title.TextStrokeTransparency=.3;title.TextSize=19
 local sub=label(bb,"",UDim2.new(1,0,0,20),UDim2.fromOffset(0,26),Enum.Font.GothamBold,yellow);sub.TextXAlignment=Enum.TextXAlignment.Center;sub.TextStrokeTransparency=.25;sub.TextSize=12
 local function refresh()
  bb.Enabled=not model:GetAttribute("Delivered") and (player:GetAttribute("TutorialStep") or 1)>1
  local n=model:GetAttribute("Carriers") or 0
  sub.Text=n>0 and (n.."/2 ГРУЗЧИКА • "..(model:GetAttribute("Integrity") or 100).."%") or ("$"..model:GetAttribute("Value").." • ВОЗЬМИ С ДРУГОМ")
 end
 model.AttributeChanged:Connect(refresh);player:GetAttributeChangedSignal("TutorialStep"):Connect(refresh);refresh()
end
for _,model in cargo:GetChildren() do attach(model) end
local dropLabel=Instance.new("BillboardGui",world:WaitForChild("DeliveryZone"));dropLabel.Size=UDim2.fromOffset(180,60);dropLabel.StudsOffset=Vector3.new(0,4,0);dropLabel.AlwaysOnTop=true;dropLabel.MaxDistance=150
local dl=label(dropLabel,"↓ ПОГРУЗКА\nНЕСИ СЮДА",UDim2.fromScale(1,1),UDim2.fromScale(0,0),Enum.Font.GothamBlack,mint);dl.TextSize=21;dl.TextStrokeTransparency=.4;dl.TextXAlignment=Enum.TextXAlignment.Center

local summary=frame("OrderReport",UDim2.new(.72,0,0,172),UDim2.fromScale(.5,.44),ink);summary.AnchorPoint=Vector2.new(.5,.5);summary.Visible=false;summary.ZIndex=10
local border=Instance.new("UIStroke",summary);border.Color=mint;border.Thickness=2
local constraint=Instance.new("UISizeConstraint",summary);constraint.MaxSize=Vector2.new(600,172)
local summaryTitle=label(summary,"ЗАКАЗ ВЫПОЛНЕН!",UDim2.new(1,-24,0,30),UDim2.fromOffset(12,12),Enum.Font.GothamBlack,mint);summaryTitle.TextSize=20;summaryTitle.TextXAlignment=Enum.TextXAlignment.Center;summaryTitle.ZIndex=11
local summaryBody=label(summary,"",UDim2.new(1,-32,0,76),UDim2.fromOffset(16,48),Enum.Font.GothamBold,cream);summaryBody.TextWrapped=true;summaryBody.TextSize=16;summaryBody.TextXAlignment=Enum.TextXAlignment.Center;summaryBody.ZIndex=11
local summaryNext=label(summary,"",UDim2.new(1,-24,0,25),UDim2.fromOffset(12,135),Enum.Font.GothamBold,yellow);summaryNext.TextSize=13;summaryNext.TextXAlignment=Enum.TextXAlignment.Center;summaryNext.ZIndex=11
local reportGeneration=0
net:WaitForChild("Report").OnClientEvent:Connect(function(data)
 reportGeneration+=1;local generation=reportGeneration
 summary.Visible=true;toast.Visible=false
 local minutes=math.floor(data.seconds/60);local seconds=data.seconds%60
 summaryBody.Text=string.format("Время %d:%02d  •  Сохранность %d%%\nТвой заработок: $%d",minutes,seconds,data.quality,data.earned)
 task.spawn(function()
  for left=data.nextIn,1,-1 do
   if reportGeneration~=generation then return end
   summaryNext.Text="Следующий переезд через "..left.." сек."
   task.wait(1)
  end
  if reportGeneration==generation then summary.Visible=false end
 end)
end)


local starterMarker=Instance.new("BillboardGui",cargo:WaitForChild("Box"));starterMarker.Name="FirstDeliveryGuide";starterMarker.Size=UDim2.fromOffset(200,30);starterMarker.Adornee=cargo.Box.PrimaryPart;starterMarker.StudsOffset=Vector3.new(0,3.3,0);starterMarker.AlwaysOnTop=true;starterMarker.MaxDistance=90
local starterText=label(gui,"НАЧНИ С КОРОБКИ ↓",UDim2.fromScale(1,1),UDim2.fromScale(0,0),Enum.Font.GothamBlack,mint);starterText.TextXAlignment=Enum.TextXAlignment.Center;starterText.TextStrokeTransparency=.3;starterText.TextSize=16;starterText.Name="FirstCargoHint";starterText.Size=UDim2.fromOffset(230,28);starterText.AnchorPoint=Vector2.new(.5,.5);starterText.Position=UDim2.new(.5,0,0,84);starterText.BackgroundColor3=ink;starterText.BackgroundTransparency=.12;starterText.ZIndex=5;corner(starterText,8)
local function tutorial()
 local step=player:GetAttribute("TutorialStep") or 1
 tutorialTarget=nil
 for _,id in {"Box","Sofa","Fridge"} do
  local m=cargo:FindFirstChild(id)
  if m and not m:GetAttribute("Delivered") then tutorialTarget=m;break end
 end
 starterMarker.Adornee=tutorialTarget and tutorialTarget:FindFirstChild("Body")
 starterMarker.Enabled=step==1 and tutorialTarget~=nil
 starterText.Visible=starterMarker.Enabled
 for _,model in cargo:GetChildren() do local label=model:FindFirstChild("CargoLabel");if label then label.Enabled=not model:GetAttribute("Delivered") and step>1 end end
 starterText.Text=tutorialTarget and tutorialTarget.Name=="Box" and "НАЧНИ С КОРОБКИ ↓" or "ПОМОГИ С ГРУЗОМ ↓"
end
player:GetAttributeChangedSignal("TutorialStep"):Connect(tutorial)
for _,model in cargo:GetChildren() do model:GetAttributeChangedSignal("Delivered"):Connect(tutorial) end
tutorial()
local messageId=0
net.Notice.OnClientEvent:Connect(function(message)
 if summary.Visible then return end
 if touch then message=message:gsub("Q / E","ЛЕВО / ПРАВО") end
 messageId+=1;local this=messageId
 toastLabel.Text=message;toast.Visible=true
 task.delay(4,function() if this==messageId then toast.Visible=false end end)
end)
local function orderChanged()
 local rem=net:GetAttribute("Remaining") or 3
 orderLabel.Text=string.format("%02d · ",net:GetAttribute("Order") or 1)..(net:GetAttribute("OrderName") or "ПЕРЕЕЗД")
 orderLabel.TextSize=12
 progress.Text=(3-rem).." / 3 ДОСТАВЛЕНО"
 TweenService:Create(fill,TweenInfo.new(.35),{Size=UDim2.fromScale((3-rem)/3,1)}):Play()
 hint.Text=rem==0 and "Отличная работа!\nГотовим следующий переезд…" or "Забери мебель из жёлтого дома.\nДонеси до мятной зоны у машины."
end
net:GetAttributeChangedSignal("Remaining"):Connect(orderChanged);net:GetAttributeChangedSignal("Order"):Connect(function() summary.Visible=false;orderChanged() end);net:GetAttributeChangedSignal("OrderName"):Connect(orderChanged);orderChanged()
local function stormChanged()
 local phase=net:GetAttribute("Storm")
 weatherText.Text=phase=="Storm" and "≋ УРАГАН! ИЩИ УКРЫТИЕ" or phase=="Warning" and "! ВЕТЕР ЧЕРЕЗ 5 СЕК." or "☀ ТИХАЯ СМЕНА"
 weather.BackgroundColor3=phase=="Calm" and ink or Color3.fromRGB(160,76,53)
end
net:GetAttributeChangedSignal("Storm"):Connect(stormChanged);stormChanged()
local stats=player:WaitForChild("leaderstats")
local money=stats:WaitForChild("Cash")
local function moneyChanged() cash.Text="$"..money.Value end
money.Changed:Connect(moneyChanged);moneyChanged()
-- Lightweight local wind streaks, visible only during the storm.
local streaks={}
for i=1,14 do
 local p=Instance.new("Part");p.Name="WindVisual";p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Size=Vector3.new(9,.04,.08);p.Color=cream;p.Material=Enum.Material.Neon;p.Transparency=1;p.Parent=workspace;streaks[i]=p
end

local strapFolder=Instance.new("Folder",workspace);strapFolder.Name="MayhemCarryStraps"
local grips={}
local function removeGrip(p)
 local grip=grips[p]
 if not grip then return end
 grip.beam:Destroy();grip.handAttachment:Destroy();grip.cargoAttachment:Destroy()
 grips[p]=nil
end
local function updateGrips()
 local seen={}
 for _,p in Players:GetPlayers() do
  local id=p:GetAttribute("Carrying")
  local model=id and id~="" and cargo:FindFirstChild(id)
  local char=p.Character
  local hand=char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or char:FindFirstChild("HumanoidRootPart"))
  if model and model.PrimaryPart and hand and hand:IsA("BasePart") then
   seen[p]=true
   local grip=grips[p]
   if grip and (grip.hand~=hand or grip.model~=model) then removeGrip(p);grip=nil end
   if not grip then
    local a0=Instance.new("Attachment",hand);a0.Name="MayhemHandGrip"
    local a1=Instance.new("Attachment",model.PrimaryPart);a1.Name="MayhemCargoGrip"
    local beam=Instance.new("Beam",strapFolder);beam.Name="Strap_"..p.Name;beam.Attachment0=a0;beam.Attachment1=a1;beam.Width0=.13;beam.Width1=.13;beam.FaceCamera=true;beam.Segments=1;beam.Transparency=NumberSequence.new(.2);beam.LightEmission=.3
    grip={beam=beam,hand=hand,model=model,handAttachment=a0,cargoAttachment=a1,width=model:GetExtentsSize().X};grips[p]=grip
   end
   local leader=model:GetAttribute("LeaderUserId")==p.UserId
   grip.cargoAttachment.Position=Vector3.new((leader and -1 or 1)*grip.width/2,0,0)
   grip.beam.Color=ColorSequence.new(leader and yellow or mint)
  end
 end
 for p in grips do if not seen[p] then removeGrip(p) end end
end
local elapsed=0
RunService.RenderStepped:Connect(function(dt)
 elapsed+=dt
 updateGrips()
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 local held=player:GetAttribute("Carrying") or ""
 local distance=11;nearest=nil
 if root then
  for _,m in cargo:GetChildren() do
   if m.PrimaryPart and not m:GetAttribute("Delivered") then
    local d=(root.Position-m.PrimaryPart.Position).Magnitude
    if d<distance then distance=d;nearest=m end
   end
  end
 end
 if held~="" then
  local m=cargo:FindFirstChild(held)
  local n=m and m:GetAttribute("Carriers") or 1
  status.Text=m and m:GetAttribute("Blocked") and "Застрял? Поверни Q / E или отойди от стены" or ((n==2 and (m:GetAttribute("LeaderUserId")==player.UserId and "ТЫ ВЕДЁШЬ • друг помогает поворачивать  " or "ТЫ ПОМОЩНИК • Q / E — поворачивать  ") or "Позови друга — вдвоём быстрее!  ").."→ К погрузке")
  status.TextColor3=m and m:GetAttribute("Blocked") and yellow or mint
  grabButton.Text=touch and "ОТПУСТИТЬ" or "F · ОТПУСТИТЬ"
 else
  status.Text=nearest and ("F · взять: "..nearest:GetAttribute("DisplayName").."  |  Доставь к грузовику") or "Забери мебель из жёлтого дома → донеси до мятной зоны"
  status.TextColor3=cream;grabButton.Text=touch and "ВЗЯТЬ" or "F · ВЗЯТЬ"
  if (player:GetAttribute("TutorialStep") or 1)==1 and not nearest then status.Text=tutorialTarget and ("Первый груз: "..tutorialTarget:GetAttribute("DisplayName").." • "..(touch and "ВЗЯТЬ" or "F — взять")) or "Следующий заказ скоро" end
 end
 local viewport=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1000,700)
 local compact=viewport.X<650 or viewport.Y<500
 
 top.Size=UDim2.new(1,-28,0,compact and 48 or 67)
 logo.Position=UDim2.fromOffset(16,compact and 3 or 9)
 subtitle.Position=UDim2.fromOffset(17,compact and 27 or 39)
 cash.Position=UDim2.new(.7,0,0,compact and 7 or 16)
 soundButton.Position=UDim2.new(.7,-52,0,compact and 2 or 11)
 objective.Position=UDim2.fromOffset(14,compact and 67 or 88)
 objective.Size=UDim2.fromOffset(compact and 210 or 252,compact and 78 or 126)
 progress.TextSize=compact and 16 or 20
 hint.Visible=not compact
 bar.Position=UDim2.fromOffset(12,compact and 67 or 111)
 weather.Position=UDim2.new(1,-194,0,compact and 67 or 88)
 bottom.Size=touch and UDim2.new(1,-280,0,80) or UDim2.new(1,-28,0,88)
 bottom.Position=touch and UDim2.new(0,140,1,-94) or UDim2.new(0,14,1,-102)
 buttons.Position=UDim2.fromOffset(8,touch and 29 or 36)
 toast.Position=UDim2.new(.12,0,compact and .46 or .65,0)

 logo.TextSize=compact and 17 or 22
 starterText.Position=UDim2.new(.5,0,0,compact and 84 or 140)
 starterText.TextSize=compact and 14 or 16
 subtitle.Text=compact and "НЕ УРОНИ ДИВАН!" or "НЕ УРОНИ ДИВАН! / ПЕРВЫЙ РАБОЧИЙ ДЕНЬ"
 status.TextSize=compact and 11 or 14
 if touch then
  status.Text=status.Text:gsub("Q / E","ЛЕВО / ПРАВО")
  if held=="" and nearest then status.Text="ВЗЯТЬ: "..nearest:GetAttribute("DisplayName").." → к грузовику" end
 end
 for i,p in streaks do
  local storm=net:GetAttribute("Storm")=="Storm"
  p.Transparency=storm and .65 or 1
  if storm and root then p.Position=root.Position+Vector3.new(((elapsed*35+i*6)%60)-30,2+(i%4)*2,(i*11)%40-20) end
 end
end)

-- Delivery feedback stays local and does not grant rewards.
local lastDeliveries=stats:WaitForChild("Deliveries").Value
stats.Deliveries.Changed:Connect(function(value)
 if value<=lastDeliveries then lastDeliveries=value;return end
 lastDeliveries=value
 confirmation:Play()
 local flash=frame("SuccessFlash",UDim2.fromScale(1,1),UDim2.fromScale(0,0),mint)
 flash.BackgroundTransparency=.78;flash.ZIndex=0
 TweenService:Create(flash,TweenInfo.new(.55),{BackgroundTransparency=1}):Play()
 task.delay(.6,function() flash:Destroy() end)
end)
print("Moving Mayhem HUD ready")

