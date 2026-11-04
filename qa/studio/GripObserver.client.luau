
local gui=game.Players.LocalPlayer.PlayerGui:WaitForChild("MayhemHUD")
local net=game.ReplicatedStorage:WaitForChild("Mayhem")
local straps=workspace:WaitForChild("MayhemCarryStraps")
local cargo=workspace.MovingMayhem.Cargo
local results={}
results.initialMarker=gui.FirstCargoHint.Visible
local maxCount=0
straps.ChildAdded:Connect(function()maxCount=math.max(maxCount,#straps:GetChildren());gui:SetAttribute("MaxGripCount",maxCount)end)
net:GetAttributeChangedSignal("GripQAStage"):Connect(function()
 local stage=net:GetAttribute("GripQAStage")
 task.delay(.3,function()
  if stage=="held" then results.heldOne=#straps:GetChildren()==1;results.grabStep=game.Players.LocalPlayer:GetAttribute("TutorialStep")==2;results.markerHidden=not gui.FirstCargoHint.Visible
  elseif stage=="released" then results.releasedZero=#straps:GetChildren()==0
  elseif stage=="cycles" then results.cyclesClean=#straps:GetChildren()==0 and maxCount<=1
  elseif stage=="delivered" then results.deliveryStep=game.Players.LocalPlayer:GetAttribute("TutorialStep")==3
  elseif stage=="completed" then results.completeStep=game.Players.LocalPlayer:GetAttribute("TutorialStep")==4
  elseif stage=="death" then results.deathClean=#straps:GetChildren()==0 end
  gui:SetAttribute("GripQAResults",game:GetService("HttpService"):JSONEncode(results))
 end)
end)

