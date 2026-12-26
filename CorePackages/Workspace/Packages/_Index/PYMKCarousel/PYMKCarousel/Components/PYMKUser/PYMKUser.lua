local Package = script.Parent.Parent.Parent
local dependencies = require(Package.dependencies)
local parent = Package.Parent

local React = require(parent.React)
local ImpressionsTagUtility = require(parent.Impressions).ImpressionsTagUtility

local RoduxFriends = dependencies.RoduxFriends
local useSelector = dependencies.Hooks.useSelector
local SocialLibraries = dependencies.SocialLibraries
local getDeepValue = SocialLibraries.Dictionary.getDeepValue
local usePrimaryCta = require(Package.Components.PYMKUser.usePrimaryCta)
local useContextualInfo = require(Package.Components.PYMKUser.useContextualInfo)
local useUserPresence = require(Package.Components.PYMKUser.useUserPresence)
local useOnActivatedTile = require(Package.Components.PYMKUser.useOnActivatedTile)
local DirectRecommendationTypes = require(Package.Common.DirectRecommendationTypes)
local AnalyticsTypes = require(Package.Analytics.AnalyticsTypes)
local FFlagPYMKViewProfileAfterAccept = require(Package.Flags.FFlagPYMKViewProfileAfterAccept)
local FFlagLuaAppEnableSduiHomePage = require(parent.SharedFlags).FFlagLuaAppEnableSduiHomePage
local FFlagPymkCarouselExtendProps = require(parent.SharedFlags).FFlagPymkCarouselExtendProps
local FFlagProfilePlatformSeededPymk = require(parent.SharedFlags).FFlagProfilePlatformSeededPymk

local UserList = require(parent.UserList)

return function(data)
	local id = tostring(data.entity.id)

	local ref = React.useRef(nil)
	React.useEffect(function()
		ImpressionsTagUtility.AddTag(ref, data.impressionsTag, data.absolutePosition)
		return function()
			ImpressionsTagUtility.RemoveTag(ref, data.impressionsTag, data.absolutePosition)
		end
	end, { data.impressionsTag, data.absolutePosition })

	local result
	if not FFlagLuaAppEnableSduiHomePage then
		result = useSelector(function(p)
			return tostring(p.LocalUserId)
		end)
	end

	local hasIncomingFriendRequest, recommendation

	if FFlagLuaAppEnableSduiHomePage then
		hasIncomingFriendRequest = if data.recommendation then data.recommendation.hasIncomingFriendRequest else nil

		recommendation = data.recommendation or {}
	elseif FFlagPymkCarouselExtendProps then
		hasIncomingFriendRequest = useSelector(function(p)
			return getDeepValue(
				p,
				string.format("PYMKCarousel.Friends.recommendations.hasIncomingFriendRequest.%s", id)
			)
		end)
		recommendation = useSelector(function(p)
			return RoduxFriends.Selectors.selectRecommendationsForUserId(p)(result)[id] or {}
		end)

		if data.recommendation then
			hasIncomingFriendRequest = data.recommendation.hasIncomingFriendRequest
			recommendation = data.recommendation
		end
	else
		hasIncomingFriendRequest = useSelector(function(p)
			return getDeepValue(
				p,
				string.format("PYMKCarousel.Friends.recommendations.hasIncomingFriendRequest.%s", id)
			)
		end)
		recommendation = useSelector(function(p)
			return RoduxFriends.Selectors.selectRecommendationsForUserId(p)(result)[id] or {}
		end)
	end

	local friendshipStatus = useSelector(function(p)
		return RoduxFriends.Selectors.selectFriendshipStatusesByUserIds(p)({ userId = id })[id] or nil
	end)

	local contextualInfo = useContextualInfo({
		recommendation = recommendation,
		hasIncomingFriendRequest = hasIncomingFriendRequest,
		seedUserDisplayName = if FFlagProfilePlatformSeededPymk then data.seedUserDisplayName else nil,
	})
	local loadingState = {
		subtitle = false,

		contextualInfo = recommendation.contextType == nil,
	}
	local userPresence = useUserPresence({
		userId = id,
		entityType = data.entity.type,
		forceFetchUserPresence = data.forceFetchUserPresence,
	})
	local onRowActivated = useOnActivatedTile({
		userId = id,
		openProfilePeekView = data.openProfilePeekView,
		absolutePosition = data.absolutePosition,
		recommendation = recommendation,
		recommendationSessionId = data.recommendationSessionId,
		fireAnalyticsEvent = data.fireAnalyticsEvent,
		friendshipStatus = friendshipStatus,
		userPresenceType = userPresence,
		analyticsSurface = if FFlagPymkCarouselExtendProps then data.analyticsSurface else nil,
	})
	local primaryCta = usePrimaryCta({
		entityId = id,
		showToast = data.showToast,
		fireAnalyticsEvent = data.fireAnalyticsEvent,
		absolutePosition = data.absolutePosition,
		entityType = data.entity.type,
		onViewProfile = if FFlagPYMKViewProfileAfterAccept then onRowActivated else nil,
		recommendation =
			if FFlagPymkCarouselExtendProps or FFlagLuaAppEnableSduiHomePage then data.recommendation else nil,
	})

	local row = data.createRow({
		primaryCta = primaryCta,
		secondaryCta = nil,
		contextualInfo = contextualInfo,
		loadingState = loadingState,
		presence = userPresence,
		trailingContent = nil,
		onRowActivated = onRowActivated,
	})

	if row then
		return React.cloneElement(row, { ref = ref })
	end
	return nil
end