local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local LocalizationService = game:GetService("LocalizationService")

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local Enums = SocialLuaAnalytics.Analytics.Enums
local Contexts = Enums.Contexts
local EventTypes = Enums.EventTypes

local EventNames = require(script.Parent.EventNames)
local BtnValues = require(script.Parent.BtnValues)

local FFlagLuaAppSearchPeopleUnifiedSchemaFields = require(parent.SharedFlags).FFlagLuaAppSearchPeopleUnifiedSchemaFields

local function concatToString(list): string
	return if list then table.concat(list, ",") else ""
end

local function acceptAnyValue(value)
	return value
end

return {
	[EventNames.PlayerTileImpressions] = {
		context = Contexts.PlayerSearch,
		eventType = EventTypes.PlayerTileImpressions,
		formatRulesForAdditionalInfo = {
			tilePos = concatToString,
			playerId = concatToString,
			playerName = concatToString,
			rowInSort = concatToString,
		},
	},
	[EventNames.NavigateToAddFriendsBtn] = {
		context = Contexts.PlayerSearch,
		eventType = EventTypes.ButtonClick,
		additionalInfo = { btn = BtnValues.NavigateToAddFriends },
	},
	[EventNames.PlayerFriendRequest] = {
		context = Contexts.PlayerSearch,
		eventType = EventTypes.PlayerFriendAdd,
		formatRulesForAdditionalInfo = {
			playerId = acceptAnyValue,
			tilePos = acceptAnyValue,
			contextualInfoType = acceptAnyValue,
			rowInSort = acceptAnyValue,
			positionInRow = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then acceptAnyValue else nil,
			feedRowNumber = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then acceptAnyValue else nil,
			interactionUuid = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then acceptAnyValue else nil,
			pageContext = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then acceptAnyValue else nil,
		},
		additionalInfo = {
			locale = LocalizationService.RobloxLocaleId,
			contentType = FFlagLuaAppSearchPeopleUnifiedSchemaFields and "User" or nil,
			actionType = FFlagLuaAppSearchPeopleUnifiedSchemaFields and "RequestFriendship" or nil,
		},
	},
	[EventNames.PlayerFriendAccept] = {
		context = Contexts.PlayerSearch,
		eventType = EventTypes.PlayerFriendAccept,
		formatRulesForAdditionalInfo = {
			playerId = acceptAnyValue,
			tilePos = acceptAnyValue,
			contextualInfoType = acceptAnyValue,
			rowInSort = acceptAnyValue,
			positionInRow = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then acceptAnyValue else nil,
			feedRowNumber = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then acceptAnyValue else nil,
			interactionUuid = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then acceptAnyValue else nil,
			pageContext = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then acceptAnyValue else nil,
		},
		additionalInfo = {
			locale = LocalizationService.RobloxLocaleId,
			contentType = FFlagLuaAppSearchPeopleUnifiedSchemaFields and "User" or nil,
			actionType = FFlagLuaAppSearchPeopleUnifiedSchemaFields and "AcceptFriendship" or nil,
		},
	},
	[EventNames.PlayerTileClick] = {
		context = Contexts.PlayerSearch,
		eventType = EventTypes.PlayerTileClick,
		formatRulesForAdditionalInfo = {
			playerId = acceptAnyValue,
			tilePos = acceptAnyValue,
			contextualInfoType = acceptAnyValue,
			rowInSort = acceptAnyValue,
			positionInRow = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then acceptAnyValue else nil,
			feedRowNumber = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then acceptAnyValue else nil,
			interactionUuid = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then acceptAnyValue else nil,
			pageContext = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then acceptAnyValue else nil,
		},
		additionalInfo = {
			locale = LocalizationService.RobloxLocaleId,
			contentType = FFlagLuaAppSearchPeopleUnifiedSchemaFields and "User" or nil,
			actionType = FFlagLuaAppSearchPeopleUnifiedSchemaFields and "OpenProfile" or nil,
		},
	},
	[EventNames.UserSearchLoadingTime] = {
		context = Contexts.PlayerSearch,
		eventType = EventTypes.LoadingTime,
		formatRulesForAdditionalInfo = {
			status = acceptAnyValue,
			loadingTime = acceptAnyValue,
			loadingThreshold = acceptAnyValue,
			nextPage = acceptAnyValue,
		},
		additionalInfo = {
			fetch = "userSearch",
			locale = LocalizationService.RobloxLocaleId,
		},
	},
	[EventNames.UserSearchLoaded] = {
		context = Contexts.PlayerSearch,
		eventType = EventTypes.PageLoad,
		formatRulesForAdditionalInfo = {
			status = acceptAnyValue,
			nextPage = acceptAnyValue,
		},
		additionalInfo = { locale = LocalizationService.RobloxLocaleId },
	},
	[EventNames.UserSearchBarOpen] = {
		context = Contexts.PlayerSearch,
		eventType = EventTypes.Search,
		formatRulesForAdditionalInfo = {
			kwd = acceptAnyValue,
			currentPage = acceptAnyValue,
		},
		additionalInfo = {
			act = "open",
			locale = LocalizationService.RobloxLocaleId,
		},
	},
	[EventNames.UserSearchBarCancel] = {
		context = Contexts.PlayerSearch,
		eventType = EventTypes.Search,
		formatRulesForAdditionalInfo = {
			kwd = acceptAnyValue,
			currentPage = acceptAnyValue,
		},
		additionalInfo = {
			act = "cancel",
			locale = LocalizationService.RobloxLocaleId,
		},
	},
	[EventNames.UserSearchBarSubmit] = {
		context = Contexts.PlayerSearch,
		eventType = EventTypes.Search,
		formatRulesForAdditionalInfo = {
			kwd = acceptAnyValue,
			currentPage = acceptAnyValue,
		},
		additionalInfo = {
			act = "search",
			locale = LocalizationService.RobloxLocaleId,
		},
	},
}