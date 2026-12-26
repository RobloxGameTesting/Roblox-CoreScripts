local TopicInfosRodux = script:FindFirstAncestor("TopicInfosRodux")
local parent = TopicInfosRodux.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)
local FFlagEnableTopSongsSort = require(parent.SharedFlags).FFlagEnableTopSongsSort

local displayIcons = {
	default = "LuaApp/category/filter_default",
	Featured = "LuaApp/category/filter_featured",
	FriendActivity = "LuaApp/category/filter_friendsplaying",
	MyFavorite = "LuaApp/category/filter_myfavorites",
	MyRecent = "LuaApp/category/filter_continueplaying",
	Popular = "LuaApp/category/filter_popular",
	PopularInCountry = "LuaApp/category/filter_popularnearyou",
	TopGrossing = "LuaApp/category/filter_topearning",
	TopRated = "LuaApp/category/filter_toprated",
	TopRetaining = "LuaApp/category/filter_recommended",
}

local TopicInfoModel = {}
TopicInfoModel.__index = TopicInfoModel

function TopicInfoModel.new()
	local self = { dataSource = DiscoveryTypes.DataSourceType.Unknown }

	setmetatable(self, TopicInfoModel)

	return self
end

function TopicInfoModel.mockFromExploreJsonData(sortId, treatmentType, gameSetTypeId)
	local topicInfoModel = TopicInfoModel.fromExploreJsonData({
		sortDisplayName = "",
		sortId = sortId,
		gameSetTargetId = 0,
		gameSetTypeId = gameSetTypeId or 0,
		topicLayoutData = {},
		treatmentType = treatmentType,
	})

	return topicInfoModel
end

function TopicInfoModel.mockFromOmniApi(topicId)
	local topicInfoModel = TopicInfoModel.fromOmniApi({
		topicId = topicId,
		topic = "",
		treatmentType = "",
	})
	return topicInfoModel
end

function TopicInfoModel.fromExploreJsonData(data)
	local topicInfoModel = TopicInfoModel.new()
	topicInfoModel.dataSource = DiscoveryTypes.DataSourceType.ExploreApi
	topicInfoModel.displayName = data.sortDisplayName
	topicInfoModel.name = data.sortId
	topicInfoModel.subtitle = data.subtitle
	topicInfoModel.token = ""
	topicInfoModel.gameSetTargetId = data.gameSetTargetId
	topicInfoModel.gameSetTypeId = tostring(data.gameSetTypeId)
	topicInfoModel.topicLayoutData = data.topicLayoutData
	topicInfoModel.treatmentType = data.treatmentType
	topicInfoModel.appliedFilters = data.appliedFilters
	topicInfoModel.subtitle = data.subtitle

	if FFlagEnableTopSongsSort then
		topicInfoModel.contentType = data.contentType
	end

	if topicInfoModel.name ~= nil then
		topicInfoModel.displayIcon = displayIcons[topicInfoModel.name]
	end
	if topicInfoModel.displayIcon == nil then
		topicInfoModel.displayIcon = "LuaApp/category/filter_default"
	end

	topicInfoModel.uniqueKey = topicInfoModel.name
	topicInfoModel.analyticsTypeId = topicInfoModel.gameSetTypeId

	return topicInfoModel
end

function TopicInfoModel.fromOmniApi(data)
	local topicInfoModel = TopicInfoModel.new()
	topicInfoModel.dataSource = DiscoveryTypes.DataSourceType.DiscoveryApi
	topicInfoModel.displayName = data.topic
	topicInfoModel.topicId = tostring(data.topicId)
	topicInfoModel.subtitle = data.subtitle
	topicInfoModel.sortSubId = data.sortSubId
	topicInfoModel.analyticsData = data.analyticsData
	topicInfoModel.treatmentType = data.treatmentType

	topicInfoModel.uniqueKey = topicInfoModel.topicId
	topicInfoModel.analyticsTypeId = topicInfoModel.topicId

	return topicInfoModel
end

function TopicInfoModel.fromOmniAutocompleteApi(data)
	local topicInfoModel = TopicInfoModel.new()
	topicInfoModel.dataSource = DiscoveryTypes.DataSourceType.OmniAutocompleteApi
	topicInfoModel.displayName = data.sortDisplayName
	topicInfoModel.name = data.sortId
	topicInfoModel.topicLayoutData = data.topicLayoutData or {}

	topicInfoModel.uniqueKey = topicInfoModel.name
	topicInfoModel.analyticsTypeId = topicInfoModel.name
	topicInfoModel.gameSetTypeId = topicInfoModel.name

	return topicInfoModel
end

function TopicInfoModel.makeTopSearchTopicKey(a, b): string
	return `{a}_{b}`
end

function TopicInfoModel.fromTopSearchApi(data, searchUuid: string)
	local topicInfoModel = TopicInfoModel.new()
	topicInfoModel.dataSource = DiscoveryTypes.DataSourceType.SearchApi
	topicInfoModel.topicId = tostring(data.topicId)
	topicInfoModel.treatmentType = data.treatmentType
	topicInfoModel.topicLayoutData = data.topicLayoutData or {}
	topicInfoModel.searchUuid = searchUuid

	topicInfoModel.uniqueKey = TopicInfoModel.makeTopSearchTopicKey(topicInfoModel.searchUuid, topicInfoModel.topicId)
	topicInfoModel.analyticsTypeId = topicInfoModel.uniqueKey

	return topicInfoModel
end

function TopicInfoModel.makeSearchTopicKey(a, b)
	return TopicInfoModel.makeTopSearchTopicKey(a, b)
end

function TopicInfoModel.fromSearchApi(data, searchUuid: string)
	return TopicInfoModel.fromTopSearchApi(data, searchUuid)
end

function TopicInfoModel:isOmni(): boolean
	return self.dataSource == DiscoveryTypes.DataSourceType.DiscoveryApi
end

function TopicInfoModel.isSponsored(p): boolean
	if p.topicId == "400000000" then
		return true
	elseif p.gameSetTypeId == "27" then
		return true
	end

	return false
end

return TopicInfoModel