local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local Players = game:GetService("Players")

local IXPServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper
local isUserChatEnabled = require(ExpChat.isUserChatEnabled)

local set = {}

local function logChatWindowLayoutExposure(key: string)
	if set[key] then
		return
	end
	local localPlayer = Players.LocalPlayer
	if localPlayer == nil or not isUserChatEnabled(localPlayer.ChatAvailabilityStatus) then
		return
	end
	set[key] = true
	IXPServiceWrapper:LogFlagLinkedUserLayerExposure(key)
end

return logChatWindowLayoutExposure