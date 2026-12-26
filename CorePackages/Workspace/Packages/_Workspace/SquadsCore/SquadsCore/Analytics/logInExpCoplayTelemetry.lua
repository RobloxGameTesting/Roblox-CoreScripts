local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local EventNames = require(SquadsCore.Analytics.EventNames)
local SquadCoplayJoin = require(SquadsCore.Enums.SquadCoplayJoin)
local SquadLocationEnum = require(SquadsCore.Enums.SquadLocationEnum)
local FFlagEncodeSquadMembersUpdated = require(SquadsCore.Flags.FFlagEncodeSquadMembersUpdated)
local encodeSquadMembers = require(SquadsCore.Common.encodeSquadMembers)

local Cryo = require(parent.Cryo)
local RoduxSquads = require(parent.RoduxSquads)

local fn = if FFlagEncodeSquadMembersUpdated
	then require(SquadsCore.Common.encodeUserIds)
	else function(value)
		local success, result = pcall(function()
			return HttpService:JSONEncode(value)
		end)

		if success then
			return result
		end

		return "[]"
	end

return function(partyId: string, list, p, partyCoplayEvent, callback)
	if p == SquadLocationEnum.InExperience then
		local userIdSet = {}
		local userIds = {}
		for _, item in ipairs(list) do
			local userId = item.userId
			userIdSet[userId] = true
		end

		for _, player in Players:GetPlayers() do
			if userIdSet[player.UserId] then
				table.insert(userIds, player.UserId)
			end
		end

		local mapped
		local partyPlayersInGameInstanceUserIds, partyTotalSizeUserIds

		if FFlagEncodeSquadMembersUpdated then
			partyPlayersInGameInstanceUserIds = fn(userIds)
			partyTotalSizeUserIds = encodeSquadMembers(list)
		else
			mapped = Cryo.List.map(list, function(item)
				return item.userId
			end)

			partyPlayersInGameInstanceUserIds = fn(userIds)
			partyTotalSizeUserIds = fn(mapped)
		end

		callback(EventNames.PartyCoplay, {
			partyCoplayEvent = partyCoplayEvent,
			partyId = partyId,
			partyPlayersInGameInstanceCount = #userIds,
			partyPlayersInGameInstanceUserIds = partyPlayersInGameInstanceUserIds,
			partyTotalSize = if FFlagEncodeSquadMembersUpdated then #list else #mapped,
			partyTotalSizeUserIds = partyTotalSizeUserIds,
		})
	end
end