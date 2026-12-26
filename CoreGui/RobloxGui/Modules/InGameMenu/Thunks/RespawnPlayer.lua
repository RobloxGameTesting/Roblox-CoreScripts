local AvatarEditorService = game:GetService("AvatarEditorService")
local Players = game:GetService("Players")

local Package = script.Parent.Parent

local CloseMenu = require(Package.Thunks.CloseMenu)
local SetRespawning = require(Package.Actions.SetRespawning)
local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)

return function(object)
	local state = object:getState()
	if state.respawn.enabled then
		AvatarEditorService:BustAvatarFetchCache()

		if state.respawn.customCallback then
			state.respawn.customCallback:Fire()
		else
			local character = Players.LocalPlayer.Character
			if character ~= nil then
				local humanoid = character:FindFirstChild("Humanoid")
				if humanoid ~= nil and humanoid:IsA("Humanoid") then
					humanoid.Health = 0
				end
			end
		end
	end

	object:dispatch(SetRespawning(false))
	object:dispatch(CloseMenu)
	SendAnalytics(Constants.AnalyticsInGameMenuName, Constants.AnalyticsRespawnCharacterName, {
		confirmed = Constants.AnalyticsConfirmedName,
	})
end