local Players = game:GetService("Players")

local function getLocalUserId(p): string?
	p = p or Players

	local localPlayer = p.LocalPlayer
	if localPlayer then
		return tostring(localPlayer.UserId)
	end

	return nil
end

return getLocalUserId