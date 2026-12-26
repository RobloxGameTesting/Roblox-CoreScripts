local ProfileInsights = script:FindFirstAncestor("ProfileInsights")
local parent = ProfileInsights.Parent

local Cryo = require(parent.Cryo)

local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

local FFlagPlayerSearchEnableOnlineFrequents = require(parent.SharedFlags).FFlagPlayerSearchEnableOnlineFrequents
local FFlagProfileInsightsParseClassmates = require(parent.SharedFlags).FFlagProfileInsightsParseClassmates
local FFlagProfileInsightsKeyByRankingStrategy = require(parent.SharedFlags).FFlagProfileInsightsKeyByRankingStrategy
local FFlagTrustedFriendCandidatesSection = require(parent.SharedFlags).FFlagTrustedFriendCandidatesSection
local FFlagCoplayHistoryGameJoinCard = require(parent.SharedFlags).FFlagCoplayHistoryGameJoinCard

local function hasNumberValue(value: number?): boolean -- 3 equivalent calls inferred from this helper
	return value ~= nil and value ~= -1
end

local v = {
	mutualFriendInsight = {
		field = "mutualFriends",
		hasValue = function(value): boolean
			return #value.mutualFriends > 0
		end,
	},
	offlineFrequentsInsight = {
		field = "isOfflineFrequents",
		hasValue = function(value): boolean
			return value.isOfflineFrequents == true
		end,
	},
	playedTogetherInsight = if FFlagPlayerSearchEnableOnlineFrequents
		then {
			field = "isOfflineFrequents",
			hasValue = function(value): boolean
				return value.isOfflineFrequents == true
			end,
		}
		else nil,

	friendshipAgeInsight = {
		field = "friendshipAgeUnixSeconds",
		hasValue = function(value)
			return hasNumberValue(value.friendshipAgeUnixSeconds) -- inferred equivalent call
		end,
	},
	friendRequestOriginInsight = {
		field = "friendRequestOriginSource",
		hasValue = function(value)
			if FFlagTrustedFriendCandidatesSection then
				return hasNumberValue(value.friendRequestOriginSource) -- inferred equivalent call
			end

			local friendRequestOriginSource = value.friendRequestOriginSource
			return friendRequestOriginSource ~= nil and friendRequestOriginSource ~= -1
		end,
	},
	accountCreationDateInsight = {
		field = "accountCreationDateUnixSeconds",
		hasValue = function(value)
			return hasNumberValue(value.accountCreationDateUnixSeconds) -- inferred equivalent call
		end,
	},
	accountLocationInsight = {
		field = "localizedCountryName",
		hasValue = function(value): boolean
			local localizedCountryName = value.localizedCountryName
			return localizedCountryName ~= nil and localizedCountryName ~= ""
		end,
	},
	classmatesInsight = if FFlagProfileInsightsParseClassmates
		then {
			field = "isClassmate",
			hasValue = function(value): boolean
				return value.isClassmate == true
			end,
		}
		else nil,
}

local function getRankedInsightKeys(profileInsights, profileInsight)
	local fields = {}

	for _, profileInsight2 in profileInsights do
		for k, v2 in v do
			if profileInsight2[k] and v2 and table.find(fields, v2.field) == nil and v2.hasValue(profileInsight) then
				table.insert(fields, v2.field)
			end
		end
	end
	return fields
end

local function createProfileInsight(userId: string, item)
	local profileInsight = {
		userId = userId,
		mutualFriends = {},
		targetUserId = "",
		isOfflineFrequents = false,
	}

	if not item or type(item) ~= "table" then
		return profileInsight
	end

	if item.targetUser then
		profileInsight.targetUserId = tostring(item.targetUser)
	end

	for _, profileInsight2 in item.profileInsights do
		if profileInsight2.mutualFriendInsight and profileInsight2.mutualFriendInsight.mutualFriends then
			local mutualFriends = profileInsight2.mutualFriendInsight.mutualFriends
			local mutualFriends2 = Cryo.List.foldLeft(Cryo.Dictionary.keys(mutualFriends), function(list, id)
				local mutualFriend = mutualFriends[id]
				table.insert(list, {
					id = id,
					username = mutualFriend.username,
					displayName = mutualFriend.displayName,
				})

				return list
			end, {})
			profileInsight.mutualFriends = mutualFriends2
		end
		if profileInsight2.offlineFrequentsInsight then
			local offlineFrequentsInsight = profileInsight2.offlineFrequentsInsight

			profileInsight.isOfflineFrequents = offlineFrequentsInsight.havePlayedTogether
		end
		if FFlagPlayerSearchEnableOnlineFrequents and profileInsight2.playedTogetherInsight then
			local playedTogetherInsight = profileInsight2.playedTogetherInsight
			profileInsight.isOfflineFrequents = profileInsight.isOfflineFrequents
				or playedTogetherInsight.havePlayedTogether
		end

		if FFlagCoplayHistoryGameJoinCard then
			local playedTogetherInsight = profileInsight2.playedTogetherInsight
			if playedTogetherInsight and playedTogetherInsight.havePlayedTogether then
				local mostFrequentUniverseId = tonumber(playedTogetherInsight.mostFrequentUniverseId)
				if mostFrequentUniverseId ~= nil and mostFrequentUniverseId > 0 then
					profileInsight.mostFrequentUniverseId = tostring(playedTogetherInsight.mostFrequentUniverseId)
				end
			end
		end
		if profileInsight2.friendshipAgeInsight then
			local friendshipAgeInsight = profileInsight2.friendshipAgeInsight
			profileInsight.friendshipAgeUnixSeconds = friendshipAgeInsight.friendsSinceDateTime
				and friendshipAgeInsight.friendsSinceDateTime.seconds
				or -1
		end

		if profileInsight2.friendRequestOriginInsight then
			local friendRequestOriginInsight = profileInsight2.friendRequestOriginInsight
			profileInsight.friendRequestOriginSource = friendRequestOriginInsight.friendRequestOriginSource or -1
		end
		if profileInsight2.accountCreationDateInsight then
			local accountCreationDateInsight = profileInsight2.accountCreationDateInsight
			local seconds = accountCreationDateInsight.accountCreatedDateTime
				and accountCreationDateInsight.accountCreatedDateTime.seconds
				or -1

			profileInsight.accountCreationDateUnixSeconds = seconds
		end
		if profileInsight2.accountLocationInsight then
			local accountLocationInsight = profileInsight2.accountLocationInsight
			profileInsight.localizedCountryName = accountLocationInsight and accountLocationInsight.localizedCountryName
				or ""
		end

		if FFlagProfileInsightsParseClassmates and profileInsight2.classmatesInsight then
			profileInsight.isClassmate = profileInsight2.classmatesInsight.isClassmate == true
		end
		if profileInsight2.accountCreationDateInsight then
			local accountCreationDateInsight = profileInsight2.accountCreationDateInsight
			if
				accountCreationDateInsight
				and accountCreationDateInsight.namespace
				and accountCreationDateInsight.verifiedAgeBandLabel
			then
				profileInsight.userAgeVerifiedBracket = `{accountCreationDateInsight.namespace}.{accountCreationDateInsight.verifiedAgeBandLabel}`
			end
		end
	end
	if FFlagProfileInsightsKeyByRankingStrategy then
		profileInsight.rankedInsightKeys = getRankedInsightKeys(item.profileInsights, profileInsight)
	end

	return profileInsight
end

local function createProfileInsightsList(items)
	local profileInsights = {}

	if not items or type(items) ~= "table" then
		return profileInsights
	end

	for _, item in items do
		local profileInsight = createProfileInsight(item.targetUser, item)
		table.insert(profileInsights, profileInsight)
	end

	return profileInsights
end

local function createProfileInsightsSignalList()
	local v = {}
	local signal, setProfileInsights = createSignal(v)
	return {
		getProfileInsights = signal,
		setProfileInsights = setProfileInsights,
	}
end

return {
	createProfileInsightsSignalList = createProfileInsightsSignalList,
	createProfileInsightsList = createProfileInsightsList,
	createProfileInsight = createProfileInsight,
}