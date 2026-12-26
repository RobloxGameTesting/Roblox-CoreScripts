local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local StudioService = if RunService:IsStudio() then game:GetService("StudioService") else nil

local function useLocalUserId(p)
	p = p or Players
	if p.LocalPlayer then
		return p.LocalPlayer.UserId
	elseif StudioService then
		return StudioService:GetUserId()
	end
	return 0
end

return useLocalUserId