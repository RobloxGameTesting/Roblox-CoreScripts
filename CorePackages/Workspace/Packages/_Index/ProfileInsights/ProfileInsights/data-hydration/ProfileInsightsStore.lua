local ProfileInsights = script:FindFirstAncestor("ProfileInsights")
local parent = ProfileInsights.Parent
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal
local createComputed = Signals.createComputed
local ProfileInsightsModel = require(script.Parent.ProfileInsightsModel)
local HttpService = game:GetService("HttpService")

local timeout = game:DefineFastInt("ProfileInsightsStoreHttpTimeout", 1500)

local FFlagAddFriendsPageTrustedFriendRequestSection = require(parent.SharedFlags).FFlagAddFriendsPageTrustedFriendRequestSection
local FFlagUserSearchClassmatesInsight = require(parent.SharedFlags).FFlagUserSearchClassmatesInsight

local UrlBuilder = require(parent.UrlBuilder)
local urlBuilder = UrlBuilder.UrlBuilder
local UrlBase = UrlBuilder.UrlBase
local url = urlBuilder.new({
	base = UrlBase.APIS,
	path = "profile-insights-api/v1/multiProfileInsights",
})()

local function makeHttpCall(userIds, count: number?, rankingStrategy: string?, callback)
	local internal = HttpService:RequestInternal({
		Url = url,
		Method = "POST",
		Body = HttpService:JSONEncode({
			userIds = userIds,
			count = if FFlagUserSearchClassmatesInsight and count then count
				elseif rankingStrategy then nil
				else count or 2,
			rankingStrategy = rankingStrategy,
		}),
		Timeout = timeout,
		CachePolicy = Enum.HttpCachePolicy.None,
		Priority = 0,
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
		RequestType = Enum.HttpRequestType.Default,
	})

	internal:Start(function(flag, p)
		local result
		local success = false
		if p and p.Body then
			success, result = pcall(function()
				return HttpService:JSONDecode(p.Body)
			end)
		end
		callback(if flag then success else false, result)
	end)
end

local function createFetchResult(status: string, data) -- 12 equivalent calls inferred from this helper
	return {
		status = status,
		data = data,
	}
end

return createComputed(function(_)
	local profileInsightsSignalLists = {}

	local profileInsightsSignalLists2 = {}

	local profileInsightsSignalList = ProfileInsightsModel.createProfileInsightsSignalList()

	local function getCacheKey(userIds, count: number?, rankingStrategy: string?): string -- 2 equivalent calls inferred from this helper
		return table.concat(userIds, ",") .. tostring(count) .. tostring(rankingStrategy)
	end

	local function mergeWithExisting(key: string, items)
		local profileInsightsSignalList = profileInsightsSignalLists2[key]
		if profileInsightsSignalList then
			local targetUserIdSet = {}

			local list = { table.unpack(profileInsightsSignalList.getProfileInsights(false)) }
			local flag = false
			for _, item in list do
				targetUserIdSet[item.targetUserId] = true
			end
			for _, item in items do
				if not targetUserIdSet[item.targetUserId] then
					targetUserIdSet[item.targetUserId] = true
					table.insert(list, item)
					flag = true
				end
			end
			return if flag then list else profileInsightsSignalList.getProfileInsights(false)
		end

		return items
	end

	local function getProfileInsightsByUserId(params)
		local userIds = params.userIds
		local count = params.count
		local rankingStrategy = params.rankingStrategy
		if not userIds or #userIds == 0 then
			return createSignal(createFetchResult("success", {})) -- inferred equivalent call
		end
		local cacheKey = getCacheKey(userIds, count, rankingStrategy) -- inferred equivalent call
		if
			FFlagAddFriendsPageTrustedFriendRequestSection
			and params.skipFetch
			and not profileInsightsSignalLists[cacheKey]
		then
			return createSignal(createFetchResult("success", profileInsightsSignalList)) -- inferred equivalent call
		end
		if profileInsightsSignalLists[cacheKey] and not params.forceFetch then
			return createSignal(createFetchResult("success", profileInsightsSignalLists[cacheKey])) -- inferred equivalent call
		end
		if not profileInsightsSignalLists[cacheKey] then
			profileInsightsSignalLists[cacheKey] = ProfileInsightsModel.createProfileInsightsSignalList()
		end

		if FFlagAddFriendsPageTrustedFriendRequestSection and params.skipFetch then
			return createSignal(createFetchResult("success", profileInsightsSignalLists[cacheKey])) -- inferred equivalent call
		end

		local fetchResult = createFetchResult("fetching", profileInsightsSignalLists[cacheKey]) -- inferred equivalent call

		local signal, fn = createSignal(fetchResult)
		makeHttpCall(userIds, count, rankingStrategy, function(flag, p)
			if flag and p.userInsights then
				profileInsightsSignalLists[cacheKey].setProfileInsights(
					ProfileInsightsModel.createProfileInsightsList(p.userInsights)
				)
				local fetchResult = createFetchResult("success", profileInsightsSignalLists[cacheKey]) -- inferred equivalent call
				fn(fetchResult)
			else
				fn(createFetchResult("failed", profileInsightsSignalLists[cacheKey])) -- inferred equivalent call
			end
		end)
		return signal
	end

	local function getProfileInsightsByPage(params)
		local v = if params.pageId then params.pageId else HttpService:GenerateGUID(false)
		local userIds = params.userIds
		local count = params.count
		local rankingStrategy = params.rankingStrategy
		if not profileInsightsSignalLists2[v] then
			profileInsightsSignalLists2[v] = ProfileInsightsModel.createProfileInsightsSignalList()
		end

		if not userIds or #userIds == 0 then
			return createSignal(createFetchResult("success", profileInsightsSignalLists2[v])) -- inferred equivalent call
		end
		local cacheKey = getCacheKey(userIds, count, rankingStrategy) -- inferred equivalent call
		if profileInsightsSignalLists[cacheKey] then
			profileInsightsSignalLists2[v].setProfileInsights(mergeWithExisting(
				v,
				profileInsightsSignalLists[cacheKey].getProfileInsights(false)
			))
			return createSignal(createFetchResult("success", profileInsightsSignalLists2[v])) -- inferred equivalent call
		end

		profileInsightsSignalLists[cacheKey] = ProfileInsightsModel.createProfileInsightsSignalList()
		local signal, fn = createSignal(createFetchResult("success", profileInsightsSignalLists2[v])) -- inferred equivalent call
		makeHttpCall(userIds, count, rankingStrategy, function(flag, p)
			if flag and p.userInsights then
				local profileInsightsList = ProfileInsightsModel.createProfileInsightsList(p.userInsights)

				profileInsightsSignalLists[cacheKey].setProfileInsights(profileInsightsList)

				profileInsightsSignalLists2[v].setProfileInsights(mergeWithExisting(v, profileInsightsList))
				fn(createFetchResult("success", profileInsightsSignalLists2[v])) -- inferred equivalent call
			else
				fn(createFetchResult("failed", {})) -- inferred equivalent call
			end
		end)

		return signal
	end

	return {
		getProfileInsightsByUserId = getProfileInsightsByUserId,
		getProfileInsightsByPage = getProfileInsightsByPage,
	}
end)