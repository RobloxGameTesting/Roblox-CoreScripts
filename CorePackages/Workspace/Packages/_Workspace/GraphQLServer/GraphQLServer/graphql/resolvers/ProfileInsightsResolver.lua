local parent = script:FindFirstAncestor("GraphQLServer").Parent
local HttpService = game:GetService("HttpService")

local Cryo = require(parent.Cryo)

local generatedTypes = require(script.Parent.Parent.generatedTypes)

local LuauPolyfill = require(parent.LuauPolyfill)

local ProfileInsightsConnector = require(script.Parent.Parent.connectors.ProfileInsightsConnector)
local findProfileInsightsByUserIds = ProfileInsightsConnector.findProfileInsightsByUserIds
local findProfileInsightsByUserIdsFeed = ProfileInsightsConnector.findProfileInsightsByUserIdsFeed

local SharedFlags = require(parent.SharedFlags)
local FFlagPlayerSearchEnableOnlineFrequents = SharedFlags.FFlagPlayerSearchEnableOnlineFrequents

local function fn(p, key: string) -- 8 equivalent calls inferred from this helper
	local profileInsights = p.profileInsights

	for _, profileInsight in profileInsights do
		if profileInsight[key] then
			return profileInsight[key]
		end
	end

	return {}
end

return {
	ProfileInsights = {
		targetUserId = function(p)
			return p.targetUser
		end,
		mutualFriends = function(p)
			local result = fn(p, "mutualFriendInsight") -- inferred equivalent call
			local mutualFriends = if result then result.mutualFriends else {}

			if not mutualFriends then
				return {}
			end

			local mutualFriends2 = mutualFriends

			return Cryo.List.foldLeft(Cryo.Dictionary.keys(mutualFriends2), function(list, id)
				local mutualFriend = mutualFriends2[id]
				table.insert(list, {
					id = id,
					username = mutualFriend.username,
					displayName = mutualFriend.displayName,
				})

				return list
			end, {})
		end,
		isOfflineFrequents = function(p): boolean
			local result = fn(p, "offlineFrequentsInsight") -- inferred equivalent call

			local v
			if FFlagPlayerSearchEnableOnlineFrequents then
				v = fn(p, "playedTogetherInsight") -- inferred equivalent call
			end

			if FFlagPlayerSearchEnableOnlineFrequents then
				if result and result.havePlayedTogether or v and v.havePlayedTogether then
					return true
				end
				return false
			end
			return if result and result.havePlayedTogether then true else false
		end,

		friendshipAgeUnixSeconds = function(seconds)
			local result = fn(seconds, "friendshipAgeInsight") -- inferred equivalent call
			return result.friendsSinceDateTime and result.friendsSinceDateTime.seconds or -1
		end,
		friendRequestOriginSource = function(p)
			local result = fn(p, "friendRequestOriginInsight") -- inferred equivalent call
			return result.friendRequestOriginSource or -1
		end,
		accountCreationDateUnixSeconds = function(seconds)
			local result = fn(seconds, "accountCreationDateInsight") -- inferred equivalent call
			return result.accountCreatedDateTime and result.accountCreatedDateTime.seconds or -1
		end,

		localizedCountryName = function(p)
			local result = fn(p, "accountLocationInsight") -- inferred equivalent call
			return result and result.localizedCountryName or ""
		end,
		userAgeVerifiedBracket = function(seconds): string
			local result = fn(seconds, "userAgeVerifiedInsight") -- inferred equivalent call
			if result and result.namespace and result.verifiedAgeBandLabel then
				return `{result.namespace}.{result.verifiedAgeBandLabel}`
			end
			return ""
		end,
	},

	ProfileInsightsPages = {
		id = function(p)
			return if p.pageId then p.pageId else HttpService:GenerateGUID(false)
		end,
		profileInsights = function(p)
			return p.profileInsights
		end,
	},

	Query = {
		profilesInsights = function(_, params, p)
			return findProfileInsightsByUserIdsFeed(
				params.userIds,
				params.count,
				params.pageId,
				if FFlagPlayerSearchEnableOnlineFrequents then params.rankingStrategy else nil,
				p.fetchImpl
			)
		end,
		profilesInsightsByUserIds = function(_, params, p)
			return findProfileInsightsByUserIds(params.userIds, params.count, params.rankingStrategy, p.fetchImpl)
		end,
	},
}