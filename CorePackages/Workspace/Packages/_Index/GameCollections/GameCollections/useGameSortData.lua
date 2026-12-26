local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent
local Http = require(parent.Http)
local RetrievalStatus = Http.Enum.RetrievalStatus
local tutils = require(parent.tutils)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage
local memoize = require(parent.AppCommonLib).memoize
local TopicInfosRodux = require(parent.TopicInfosRodux)
local TopicInfosReducer = TopicInfosRodux.TopicInfosReducer
local TopicInfoModel = TopicInfosRodux.TopicInfoModel
local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameSortGroups = DiscoveryTypes.GameSortGroups
local FetchStatusRodux = require(parent.FetchStatusRodux)
local FetchStatusReducer = FetchStatusRodux.FetchStatusReducer
local FetchStatusNamespace = FetchStatusRodux.FetchStatusNamespace
local TopicContentsRodux = require(parent.TopicContentsRodux)
local TopicContentsReducer = TopicContentsRodux.TopicContentsReducer
local LoggingProtocol = require(parent.LoggingProtocol)
local reportWarning = require(parent.DiscoveryAnalytics).Points.reportWarning
local getTopSearchResultsFetchName = require(parent.DiscoveryUtils).getTopSearchResultsFetchName

local memoize2 = memoize(function(p)
	local result = {}
	if p and p.sorts then
		for i, sort in ipairs(p.sorts) do
			if sort.topicId then
				result[tostring(sort.topicId)] = i
			end
		end
	end
	return result
end)

local function useGameSortData(key: string, key2: string, key3: string?)
	return useSelector(function(data)
		local gameSortDataFound = false
		local isOmni = false
		local sortIndex
		local pageId
		local entry = data.Personalization[TopicInfosReducer.key][key]

		if entry ~= nil then
			if entry:isOmni() then
				if key2 == AppPage.Home then
					local omniRecommendation = data.OmniRecommendations[key2]
					local result = memoize2(omniRecommendation)
					local entry2 = result[key]
					if entry2 then
						gameSortDataFound = true
						isOmni = true
						sortIndex = entry2
					end
				end
			else
				gameSortDataFound = true

				local games
				if key2 == AppPage.Games then
					games = GameSortGroups.Games
				elseif key2 == AppPage.Home then
					games = GameSortGroups.HomeGames
				end

				pageId = if games then data.GameSortGroups[games].pageId else nil
			end
		end

		local gameSortContents
		local sort
		local gameSortFetchingStatus
		if key2 == AppPage.SearchPage then
			if key3 then
				gameSortContents = data.Personalization[TopicContentsReducer.key][key3]
				local searchTopicKey = TopicInfoModel.makeSearchTopicKey(key3, key)
				sort = data.Personalization[TopicInfosReducer.key][searchTopicKey]

				gameSortDataFound = true

				local v = data.RequestsStatus.SearchesInGamesStatus[key3]

				if v == "Removed" then
					v = RetrievalStatus.NotStarted
				end
				local entry2 = data.FetchingStatus[getTopSearchResultsFetchName("blended", key3)]
				gameSortFetchingStatus = v or entry2
			else
				reportWarning(
					LoggingProtocol.default,
					"useGameSortData_MissingSearchUuid",
					"searchUuid is nil when pageContext is SearchPage"
				)
				gameSortDataFound = false
			end
		else
			gameSortContents = data.Personalization[TopicContentsReducer.key][key]
			sort = data.Personalization[TopicInfosReducer.key][key]
			local key4, key5

			if isOmni then
				key4 = FetchStatusNamespace.OmniRecommendations
				key5 = key2
			else
				key4 = FetchStatusNamespace.GameSorts
				key5 = key
			end

			gameSortFetchingStatus = data.Personalization[FetchStatusReducer.key][key4][key5]
		end

		return {
			sortIndex = sortIndex,
			isOmni = isOmni,
			gameSortDataFound = gameSortDataFound,
			gamesApiSortPageId = pageId,
			sort = sort,
			gameSortContents = gameSortContents,
			gameSortFetchingStatus = gameSortFetchingStatus or RetrievalStatus.NotStarted,
		}
	end, tutils.shallowEqual)
end

return useGameSortData