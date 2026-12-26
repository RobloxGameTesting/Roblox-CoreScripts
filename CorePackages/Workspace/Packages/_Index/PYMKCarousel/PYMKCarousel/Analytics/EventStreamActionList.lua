local Package = script.Parent.Parent
local dependencies = require(Package.dependencies)
local parent = Package.Parent
local EventNames = require(script.Parent.EventNames)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local SharedFlags = require(parent.SharedFlags)

local Enums = SocialLuaAnalytics.Analytics.Enums
local Contexts = Enums.Contexts
local EventTypes = Enums.EventTypes
local BtnValues = require(script.Parent.BtnValues)
local Constants = require(Package.Common.Constants)

local formatRecommendationContextType = SocialLuaAnalytics.Analytics.Formatters.formatRecommendationContextType

local getFFlagPYMKAddFriendsEntry = dependencies.getFFlagPYMKAddFriendsEntry
local FFlagLuaAppPYMKSendUserSeenCollection = SharedFlags.FFlagLuaAppPYMKSendUserSeenCollection
local FFlagLuaAppUserSeenCollectionUnifiedFields = SharedFlags.FFlagLuaAppUserSeenCollectionUnifiedFields
local FFlagPymkCarouselExtendProps = SharedFlags.FFlagPymkCarouselExtendProps

local function fn(p)
	return p
end

local function presence(p): string?
	return if p then tostring(p) else nil
end

local EventStreamActionList = {}
EventStreamActionList[EventNames.CarouselLoadedWithUsers] = {
	context = Contexts.HomePage,
	eventType = EventTypes.FriendsCarouselLoaded,
	additionalInfo = {
		source = if FFlagPymkCarouselExtendProps then nil else Constants.HomepagePYMKCarouselSourceName,
	},
	formatRulesForAdditionalInfo = {
		recommendationCount = fn,
		recommendationLimit = nil,
		refreshCount = fn,
	},
}
EventStreamActionList[EventNames.PYMKCarouselLoadingTime] = {
	context = Contexts.HomePage,
	eventType = EventTypes.LoadingTime,
	additionalInfo = {
		source = if FFlagPymkCarouselExtendProps then nil else Constants.HomepagePYMKCarouselSourceName,
	},
	formatRulesForAdditionalInfo = { loadingTime = fn },
}
EventStreamActionList[EventNames.UserSeen] = {
	context = Contexts.HomePage,
	eventType = EventTypes.UserSeen,
	additionalInfo = {
		source = if FFlagPymkCarouselExtendProps then nil else Constants.HomepagePYMKCarouselSourceName,
		isRecommendation = true,
	},
	formatRulesForAdditionalInfo = {
		absolutePosition = fn,
		recommendationContextType = formatRecommendationContextType,
		friendStatus = fn,
		recommendationRank = fn,
		userId = fn,
		contactId = fn,
		presence = presence,
	},
}
EventStreamActionList[EventNames.UserPressed] = {
	context = Contexts.HomePage,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		source = if FFlagPymkCarouselExtendProps then nil else Constants.HomepagePYMKCarouselSourceName,
		isRecommendation = true,
		btn = BtnValues.OpenPeopleList,
		contentType = "User",
		actionType = "OpenProfile",
	},
	formatRulesForAdditionalInfo = {
		absolutePosition = fn,
		positionInRow = fn,
		recommendationContextType = formatRecommendationContextType,
		recommendationId = fn,
		friendStatus = fn,
		recommendationRank = fn,
		contactId = fn,
		presence = presence,
		interactionUuid = fn,
	},
}
EventStreamActionList[EventNames.RequestFriendship] = {
	context = Contexts.HomePage,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = BtnValues.RequestFriendship,
		source = if FFlagPymkCarouselExtendProps then nil else Constants.HomepagePYMKCarouselSourceName,
		contentType = "User",
		actionType = "RequestFriendship",
	},
	formatRulesForAdditionalInfo = {
		absolutePosition = fn,
		positionInRow = fn,
		recommendationContextType = formatRecommendationContextType,
		recommendationRank = fn,
		requestedId = fn,
		contactId = fn,
		presence = presence,
		interactionUuid = fn,
	},
}
EventStreamActionList[EventNames.AcceptFriendship] = {
	context = Contexts.HomePage,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = BtnValues.AcceptFriendship,
		source = if FFlagPymkCarouselExtendProps then nil else Constants.HomepagePYMKCarouselSourceName,
	},
	formatRulesForAdditionalInfo = {
		absolutePosition = fn,
		recommendationContextType = formatRecommendationContextType,
		recommendationRank = fn,
		requestedId = fn,
		presence = presence,
	},
}
EventStreamActionList[EventNames.PYMKUserPresenceLoad] = {
	context = Contexts.HomePage,
	eventType = EventTypes.LoadingTime,
	additionalInfo = { source = "HomepagePYMKUserPresence" },
	formatRulesForAdditionalInfo = { loadingTime = fn },
}
local UserSeenCollection = EventNames.UserSeenCollection
local v

if FFlagLuaAppPYMKSendUserSeenCollection then
	v = {
		context = Contexts.HomePage,
		eventType = EventTypes.UserSeenCollection,
		additionalInfo = {
			source = if FFlagPymkCarouselExtendProps then nil else Constants.HomepagePYMKCarouselSourceName,
		},
		formatRulesForAdditionalInfo = {
			userId = fn,
			absolutePosition = fn,
			presence = fn,
			recommendationRank = fn,
			friendStatus = fn,
			recommendationContextType = fn,
			isRecommendation = fn,
			universeId = fn,
			tileCount = fn,
			sessionEventCount = fn,
			contentType = if FFlagLuaAppUserSeenCollectionUnifiedFields then fn else nil,
			interactionUuid = if FFlagLuaAppUserSeenCollectionUnifiedFields then fn else nil,
			collectionId = if FFlagLuaAppUserSeenCollectionUnifiedFields then fn else nil,
			collectionPosition = if FFlagLuaAppUserSeenCollectionUnifiedFields then fn else nil,
			positionsInRow = if FFlagLuaAppUserSeenCollectionUnifiedFields then fn else nil,
			rowNumbers = if FFlagLuaAppUserSeenCollectionUnifiedFields then fn else nil,
			feedRowNumbers = if FFlagLuaAppUserSeenCollectionUnifiedFields then fn else nil,
			totalNumberOfItems = if FFlagLuaAppUserSeenCollectionUnifiedFields then fn else nil,
		},
	}
else
	v = nil
end

EventStreamActionList[UserSeenCollection] = v

if getFFlagPYMKAddFriendsEntry() then
	local v2 = {
		context = Contexts.HomePage,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			source = if FFlagPymkCarouselExtendProps then nil else Constants.HomepagePYMKCarouselSourceName,
		},
		formatRulesForAdditionalInfo = { btn = fn },
	}
	EventStreamActionList[EventNames.CarouselGenericTileClicked] = v2
end

return EventStreamActionList