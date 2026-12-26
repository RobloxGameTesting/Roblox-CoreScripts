local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Foundation = require(parent.Foundation)
local Promise = require(parent.Promise)

local FFlagAbuseReportInExpPlayerListV3 = require(parent.SharedFlags).FFlagAbuseReportInExpPlayerListV3
local recentlyLeftSignals = require(GenericAbuseReporting.BeduiV2.Utils.Signals.recentlyLeftSignals)

local AccessoryType = Foundation.Enums.AccessoryType

local function appendRecentlyLeftItems(list, userIdSet, recentlyLeft)
	local clone = table.clone(recentlyLeft)
	table.sort(clone, function(a, b)
		return a.username:lower() < b.username:lower()
	end)

	for _, v in ipairs(clone) do
		if userIdSet[tostring(v.userId)] then
			continue
		end
		table.insert(list, {
			leading = {
				type = AccessoryType.Avatar,
				userId = v.userId,
			},
			id = tostring(v.userId),
			label = v.displayName,
			description = v.username,
			meta = {
				username = v.username,
				displayName = v.displayName,
			},
		})
	end

	return list
end

local function getUsers()
	return Promise.new(function(resolve, reject)
		local success, result = pcall(function()
			local players = Players:GetPlayers()
			table.sort(players, function(a, b)
				return a.Name:lower() < b.Name:lower()
			end)

			local result = {}
			local userIdSet = {}
			for _, player in ipairs(players) do
				if LocalPlayer and player.UserId == LocalPlayer.UserId then
					continue
				end

				if FFlagAbuseReportInExpPlayerListV3 then
					userIdSet[tostring(player.UserId)] = true
				end
				table.insert(result, {
					leading = {
						type = AccessoryType.Avatar,
						userId = player.UserId,
					},
					id = tostring(player.UserId),
					label = player.DisplayName,
					description = player.Name,
					meta = {
						username = player.Name,
						displayName = player.DisplayName,
					},
				})
			end

			if FFlagAbuseReportInExpPlayerListV3 then
				appendRecentlyLeftItems(result, userIdSet, recentlyLeftSignals.getRecentlyLeft())
			end

			return result
		end)

		if success then
			resolve(result)
		else
			reject(result)
		end
	end)
end

return getUsers