local InputUi = script:FindFirstAncestor("InputUi")
local parent = InputUi.Parent
local React = require(parent.React)
local Players = game:GetService("Players")
local ThirdPartyUserService
pcall(function()
	ThirdPartyUserService = game:GetService("ThirdPartyUserService")
end)
local GamepadDisconnectedModalView = require(script.Parent.GamepadDisconnectedModalView)

local function getPlatformOrRobloxUsername() -- 1 equivalent call inferred from this helper
	local name = ""
	if ThirdPartyUserService then
		name = ThirdPartyUserService:GetUserPlatformName()
	end
	if name == "" or name == nil then
		local localPlayer = Players.LocalPlayer
		if localPlayer then
			name = localPlayer.DisplayName or localPlayer.Name
		end
	end
	return name or ""
end

return function(_)
	local platformOrRobloxUsername = getPlatformOrRobloxUsername() -- inferred equivalent call
	return React.createElement(GamepadDisconnectedModalView, { username = platformOrRobloxUsername })
end