local Players = game:GetService("Players")

local function isLocalUserUnder13()
	local localPlayer = Players.LocalPlayer
	return localPlayer ~= nil and localPlayer:GetUnder13()
end

return isLocalUserUnder13