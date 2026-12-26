local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local Constants = require(script.Parent.Parent.Constants)
local AppPage = require(parent.RobloxAppEnums).AppPage
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useHomeSortDropDownOptions = require(parent.Home.useHomeSortDropDownOptions)
local SharedFlags = require(parent.SharedFlags)
local GetFFlagPlatformEventEnabled = SharedFlags.GetFFlagPlatformEventEnabled
local GetFStringPlatformEventUrl = SharedFlags.GetFStringPlatformEventUrl
local FFlagEnableBlackbird = SharedFlags.FFlagEnableBlackbird
local FFlagEnableBlackbirdOnFlyoutMenu = SharedFlags.FFlagEnableBlackbirdOnFlyoutMenu
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck
local FFlagEnableRMOnMorePageGUAC = SharedFlags.FFlagEnableRMOnMorePageGUAC
local FFlagEnableRMOnMorePageForAll = SharedFlags.FFlagEnableRMOnMorePageForAll
local FFlagLuaAppFixNotificationBadgeCountsSync = SharedFlags.FFlagLuaAppFixNotificationBadgeCountsSync

local FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore = SharedFlags.FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore

local useFriendRequestsBadgeCount = if FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore
	then require(script.Parent.useFriendRequestsBadgeCount)
	else nil

local FFlagEnableArgus = SharedFlags.FFlagEnableArgus
local FFlagArgoEnableMoments = SharedFlags.FFlagArgoEnableMoments
local FFlagLuaAppEnableSduiHomePage = SharedFlags.FFlagLuaAppEnableSduiHomePage
local FFlagFlyoutFilterWebViewsAndBrowserLinks = SharedFlags.FFlagFlyoutFilterWebViewsAndBrowserLinks
local FFlagFlyoutSidePanelTradesEntry = require(script.Parent.Parent.Flags.FFlagFlyoutSidePanelTradesEntry)
local FFlagFlyoutHideSortDeeplinkItems = require(script.Parent.Parent.Flags.FFlagFlyoutHideSortDeeplinkItems)
local FFlagEnableTradesEntryForNonPremium = SharedFlags.FFlagEnableTradesEntryForNonPremium
local MomentsCommon = require(parent.MomentsCommon)
local useMomentsGating = MomentsCommon.Hooks.useMomentsGating
local canRenderNativeMoments = MomentsCommon.canRenderNativeMoments

local FlyoutContentSettings = require(script.Parent.Parent.Config.FlyoutContentSettings)

local function updateNotifications(state, data, p, p2, friendRequestsBadgeCount: number?)
	local notificationCount = 0
	if state.itemType == FlyoutContentSettings.ItemType.Settings then
		notificationCount = data.MorePageSettings
	elseif state.itemType == FlyoutContentSettings.ItemType.Connections then
		if FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore then
			notificationCount = friendRequestsBadgeCount or 0
		elseif FFlagLuaAppFixNotificationBadgeCountsSync then
			notificationCount = p
		else
			notificationCount = data.MorePageFriends
		end
	elseif state.itemType == FlyoutContentSettings.ItemType.Messages then
		if FFlagLuaAppFixNotificationBadgeCountsSync then
			notificationCount = p2
		else
			notificationCount = data.MorePageMessages
		end
	end
	if notificationCount > 0 and (not state.notificationCount or state.notificationCount ~= notificationCount) then
		state.notificationCount = notificationCount
	end
end

local function shouldSkipLibraryItem(p: string, itemInfo, data): boolean
	if itemInfo == nil then
		return true
	end
	if p == FlyoutContentSettings.ItemType.AdjustScreen and not data.supportsOverscan then
		return true
	end
	if FFlagFlyoutHideSortDeeplinkItems and FlyoutContentSettings.itemIsGameSortDeeplink(itemInfo) then
		return true
	end

	if
		FFlagFlyoutFilterWebViewsAndBrowserLinks
		and not data.webViewSupported
		and FlyoutContentSettings.itemRequiresWebView(itemInfo, data.externalBrowserAllowed)
	then
		return true
	end
	if p == FlyoutContentSettings.ItemType.Favorites and not data.hasFavoritesData then
		return true
	elseif p == FlyoutContentSettings.ItemType.ContinuePlaying and not data.hasContinueData then
		return true
	elseif p == FlyoutContentSettings.ItemType.Premium and data.disablePremiumEntrypoint then
		return true
	elseif p == FlyoutContentSettings.ItemType.GiftCards and data.hideGiftCards then
		return true
	elseif p == FlyoutContentSettings.ItemType.Redeem and not data.redeemTileEnabled then
		return true
	elseif
		p == FlyoutContentSettings.ItemType.Trades
		and not data.hasPaidTradingAccess
		and not FFlagEnableTradesEntryForNonPremium
	then
		return true
	end

	if FFlagEnableBlackbird and FFlagEnableBlackbirdOnFlyoutMenu then
		if p == FlyoutContentSettings.ItemType.Premium then
			return true
		elseif p == FlyoutContentSettings.ItemType.Blackbird and data.disableBlackbirdEntrypoints then
			return true
		end
	end
	return false
end

local function useFlyoutNavigationItems()
	local FLYOUT_DEFAULT_POLICY = Constants.FLYOUT_DEFAULT_POLICY

	local data = useSelector(function(p)
		return p.NotificationBadgeCounts
	end)

	local result = useSelector(function(p)
		if not FFlagLuaAppFixNotificationBadgeCountsSync then
			return 0
		end
		local friendsCarousel = p.FriendsCarousel
		local requests = friendsCarousel and friendsCarousel.Friends and friendsCarousel.Friends.requests
		return requests and requests.receivedCount or 0
	end)

	local result2 = useSelector(function(p)
		if not FFlagLuaAppFixNotificationBadgeCountsSync then
			return 0
		end
		return p.SocialTab and p.SocialTab.UnreadConversationCount or 0
	end)

	local friendRequestsBadgeCount = if FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore
		then useFriendRequestsBadgeCount(
			if FFlagLuaAppFixNotificationBadgeCountsSync then result else data.MorePageFriends or 0
		)
		else nil
	local hasContinueData, hasFavoritesData

	if FFlagLuaAppEnableSduiHomePage then
		local homeSortDropDownOptions = useHomeSortDropDownOptions()
		hasContinueData, hasFavoritesData = React.useMemo(function()
			local v, v2
			for _, homeSortDropDownOption in homeSortDropDownOptions do
				if homeSortDropDownOption.topicId == Constants.SORT_ID_CONTINUE_PLAYING then
					v = true
				elseif homeSortDropDownOption.topicId == Constants.SORT_ID_FAVORITES then
					v2 = true
				end
			end
			return v, v2
		end, { homeSortDropDownOptions })
	else
		local result3 = useSelector(function(p)
			return p.OmniRecommendations and p.OmniRecommendations.Home
		end)
		local sorts = result3 and result3.sorts or {}
		hasContinueData, hasFavoritesData = React.useMemo(function()
			local v, v2
			for _, sort in pairs(sorts) do
				if sort.topicId == Constants.SORT_ID_CONTINUE_PLAYING then
					v = true
				elseif sort.topicId == Constants.SORT_ID_FAVORITES then
					v2 = true
				end
			end
			return v, v2
		end, { sorts })
	end

	local disablePremiumEntrypoint = useAppPolicy(function(p)
		return p.getDisablePremiumEntrypoint() or false
	end)
	local disableBlackbirdEntrypoints = useAppPolicy(function(p)
		return p.getDisableBlackbirdEntrypoints() or false
	end)
	local appPolicy = useAppPolicy(function(p)
		return p.getGiftCardSourceRefOverride()
	end)
	local redeemTileEnabled = useAppPolicy(function(p)
		return p.getRedeemTileEnabled()
	end)
	local appPolicy2 = useAppPolicy(function(p)
		return p.getLearnPlaceEnabled()
	end)
	local supportsOverscan = useAppPolicy(function(p)
		return p.getSupportsOverscan()
	end)

	local webViewSupported = not FFlagFlyoutFilterWebViewsAndBrowserLinks or useAppPolicy(function(p)
		return p.getWebViewSupport()
	end)

	local externalBrowserAllowed = if FFlagFlyoutFilterWebViewsAndBrowserLinks
		then useAppPolicy(function(p)
			return p.shouldUseExternalBrowserForMorePageItem()
		end)
		else false

	local hasPaidTradingAccess = if FFlagFlyoutSidePanelTradesEntry
		then useSelector(function(p)
			local user = p.Users[p.LocalUserId]
			if not user then
				return false
			end
			local isPremium = user.membership == Enum.MembershipType.Premium
			local hasRobloxSubscription = FFlagEnableBlackbirdCheck and user.hasRobloxSubscription == true
			return isPremium or hasRobloxSubscription
		end)
		else false

	local momentsGating = useMomentsGating()
	local isAmpPolicyEnabled = momentsGating.isAmpPolicyEnabled
	local v = not FFlagEnableRMOnMorePageGUAC or isAmpPolicyEnabled
	local hideGiftCards = not appPolicy or appPolicy == ""

	return React.useMemo(
		function()
			local myLibraryItems = {}
			local additionalNavigationItems = {}
			local data2 = {
				hasFavoritesData = hasFavoritesData,
				hasContinueData = hasContinueData,
				disablePremiumEntrypoint = disablePremiumEntrypoint,
				hideGiftCards = hideGiftCards,
				redeemTileEnabled = redeemTileEnabled,
				hasPaidTradingAccess = hasPaidTradingAccess,
				disableBlackbirdEntrypoints = disableBlackbirdEntrypoints,
				webViewSupported = webViewSupported,
				externalBrowserAllowed = externalBrowserAllowed,
				supportsOverscan = supportsOverscan,
			}
			for _, v2 in FLYOUT_DEFAULT_POLICY.MyLibrary do
				local itemInfo = FlyoutContentSettings.ItemInfo[v2]
				if shouldSkipLibraryItem(v2, itemInfo, data2) then
					continue
				end
				local clone = table.clone(itemInfo)
				updateNotifications(
					clone,
					data,
					result,
					result2,
					friendRequestsBadgeCount
				)
				table.insert(myLibraryItems, clone)
			end
			for _, v2 in FLYOUT_DEFAULT_POLICY.AdditionalNavigation do
				local itemInfo = FlyoutContentSettings.ItemInfo[v2]
				if itemInfo ~= nil then
					if v2 == FlyoutContentSettings.ItemType.Events then
						if not GetFFlagPlatformEventEnabled() or GetFStringPlatformEventUrl() == "" then
							continue
						end
					elseif v2 == FlyoutContentSettings.ItemType.Learn then
						if not appPolicy2 then
							continue
						end
					elseif
						v2 == FlyoutContentSettings.ItemType.Moments
						and (
							FFlagEnableArgus and FFlagArgoEnableMoments
							or momentsGating ~= nil and not momentsGating.isSupportedOnPlatform
							or not (
								momentsGating ~= nil and momentsGating.isFlyoutEntryEnabled
								or FFlagEnableRMOnMorePageForAll
								or v
							)
						)
					then
						continue
					end

					if
						not FFlagFlyoutFilterWebViewsAndBrowserLinks
						or webViewSupported
						or not FlyoutContentSettings.itemRequiresWebView(itemInfo, externalBrowserAllowed)
					then
						local clone = table.clone(itemInfo)
						if v2 == FlyoutContentSettings.ItemType.Moments and momentsGating ~= nil then
							if canRenderNativeMoments(momentsGating) then
								clone.context = {
									appPage = AppPage.Moments,
									destinationType = FlyoutContentSettings.DestinationType.AppPage,
								}
							else
								clone.context = {
									appUri = FlyoutContentSettings.MomentsExperienceUri,
									destinationType = FlyoutContentSettings.DestinationType.PlaceLaunch,
								}
							end
						end
						table.insert(additionalNavigationItems, clone)
					end
				end
			end

			return {
				myLibraryItems = myLibraryItems,
				additionalNavigationItems = additionalNavigationItems,
			}
		end,
		{
			hasFavoritesData,
			hasContinueData,
			FLYOUT_DEFAULT_POLICY,
			data,
			disablePremiumEntrypoint,
			disableBlackbirdEntrypoints,
			hideGiftCards,
			if FFlagFlyoutFilterWebViewsAndBrowserLinks then webViewSupported else nil,
			if FFlagFlyoutFilterWebViewsAndBrowserLinks then externalBrowserAllowed else nil,
			if FFlagFlyoutSidePanelTradesEntry then hasPaidTradingAccess else nil,
			v,
			appPolicy2,
			supportsOverscan,
			momentsGating,
			if FFlagLuaAppFixNotificationBadgeCountsSync then result else nil,
			if FFlagLuaAppFixNotificationBadgeCountsSync then result2 else nil,
			if FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore then friendRequestsBadgeCount else nil,
		}
	)
end

return useFlyoutNavigationItems