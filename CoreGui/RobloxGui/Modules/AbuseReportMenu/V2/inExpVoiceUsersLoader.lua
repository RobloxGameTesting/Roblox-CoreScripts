local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local Foundation = require(CorePackages.Packages.Foundation)
local RobloxGui = CoreGui.RobloxGui

local AccessoryType = Foundation.Enums.AccessoryType

local Promise = require(CorePackages.Packages.Promise)
local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default

return {
	type = "listItem",
	fetch = function(_)
		local success, result = pcall(function()
			return default:getRecentUsersInteractionData()
		end)

		if success then
			if not result then
				return Promise.resolve({})
			end
			local localPlayer = Players.LocalPlayer
			local list = {}
			for _, v in pairs(result) do
				local player = v.player
				local v2 = if localPlayer then player.UserId == localPlayer.UserId else false

				if player and not v2 then
					table.insert(list, {
						leading = {
							type = AccessoryType.Avatar,
							userId = player.UserId,
						},
						id = tostring(player.UserId),
						label = player.DisplayName,
						description = "@" .. player.Name,
						meta = { username = player.Name, displayName = player.DisplayName },
					})
				end
			end
			table.sort(list, function(a, b)
				return a.label < b.label
			end)
			return Promise.resolve(list)
		end
		return Promise.reject("Failed to fetch voice users")
	end,
}