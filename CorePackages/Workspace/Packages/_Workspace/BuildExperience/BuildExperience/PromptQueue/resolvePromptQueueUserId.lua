local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Players = game:GetService("Players")

local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore

local function resolvePromptQueueUserId()
	local currentUserId = tonumber(LocalUserIdStore.getCurrentUserId(false))
	if currentUserId ~= nil then
		return currentUserId
	end
	local localPlayer = Players.LocalPlayer
	return if localPlayer ~= nil then localPlayer.UserId else 0
end

return resolvePromptQueueUserId