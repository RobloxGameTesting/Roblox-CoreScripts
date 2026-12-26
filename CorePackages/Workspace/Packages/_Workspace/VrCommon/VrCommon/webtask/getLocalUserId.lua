local Players = game:GetService("Players")

local function getLocalUserId(p)
	local localPlayer = (p or Players).LocalPlayer
	return if localPlayer and localPlayer.UserId > 0 then localPlayer.UserId else nil
end

return getLocalUserId