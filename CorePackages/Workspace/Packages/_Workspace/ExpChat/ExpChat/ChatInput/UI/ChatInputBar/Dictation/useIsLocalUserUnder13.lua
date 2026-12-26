local Players = game:GetService("Players")

local function useIsLocalUserUnder13(): boolean
	local localPlayer = Players.LocalPlayer
	if localPlayer == nil then
		return false
	end

	return localPlayer:GetUnder13() == true
end

return useIsLocalUserUnder13