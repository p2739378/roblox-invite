-- Current edit-time changes after the map's text export.
-- Update this file when placements/settings change; keep server layout tables consistent.
workspace.SpawnLocation.CFrame=CFrame.new(-20,1,4)
for _,v in workspace.SpawnLocation:GetDescendants() do
 if v:IsA("Decal") or v:IsA("Texture") then v.Transparency=1 end
end
local box=workspace.MovingMayhem.Cargo.Box
box:PivotTo(CFrame.new(-17,1.85,-9))
box:SetAttribute("Home",CFrame.new(-17,1.85,-9))

