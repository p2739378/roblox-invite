
if not game:GetService("RunService"):IsStudio() then return end
local net=game.ReplicatedStorage:WaitForChild("Mayhem")
local probe=net:WaitForChild("QAProbe",25)
if not probe then return end
probe.OnClientEvent:Connect(function()
 local sofa=workspace.MovingMayhem.Cargo.Sofa
 local p=game.Players.LocalPlayer
 probe:FireServer({holders=sofa:GetAttribute("Carriers"),carrying=p:GetAttribute("Carrying"),hud=p.PlayerGui:FindFirstChild("MayhemHUD")~=nil})
end)
