local function isLocalUserUnder13()
	local localPlayer = game:GetService("Players").LocalPlayer
	if localPlayer == nil then
		return false
	end
	local success, result = pcall(function()
		return localPlayer:GetUnder13()
	end)
	return success and result == true
end

return isLocalUserUnder13