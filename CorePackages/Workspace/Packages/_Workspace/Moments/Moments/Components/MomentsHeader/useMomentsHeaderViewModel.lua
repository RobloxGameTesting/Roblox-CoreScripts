local Players = game:GetService("Players")

local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local FFlagMomentsSearchInterface = require(Moments.Flags.FFlagMomentsSearchInterface)

local AppComposition = require(parent.AppComposition)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local useCompositionLayout = AppComposition.useCompositionLayout
local useTokens = Foundation.Hooks.useTokens
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useStatusBarHeight = MomentsCommon.Hooks.useStatusBarHeight
local useIsTvRemoteDevice = require(parent.RoactUtils).Hooks.useIsTvRemoteDevice
local useSetDrawerVisible = require(parent.Drawer).Hooks.useSetDrawerVisible
local useLocalization = Localization.Hooks.useLocalization

local FFlagMomentsCreateAvatarPosts = require(parent.SharedFlags).FFlagMomentsCreateAvatarPosts
local GetFFlagMomentsAndroidTvEnabled = require(Moments.Flags.GetFFlagMomentsAndroidTvEnabled)
local FFlagMomentsFixFeedForDeviceSafeInsets = require(Moments.Flags.FFlagMomentsFixFeedForDeviceSafeInsets)
local FFlagMomentsFollowingFeed = require(Moments.Flags.FFlagMomentsFollowingFeed)
local shouldUseDeviceSafeInsets = require(parent.Display).shouldUseDeviceSafeInsets
local MomentsFeedType = require(Moments.Enums.MomentsFeedType)
local MomentsHeaderView = require(script.Parent.MomentsHeaderView)
local useTrendingFeedLabel = require(Moments.Hooks.useTrendingFeedLabel)

local Analytics = MomentsCommon.Analytics
local EventNames = Analytics.EventNames
local fireAnalyticsEvent = Analytics.fireAnalyticsEvent

local options = {
	title = "Feature.Moments.Tooltip.ShareFirstMomentTitle",
	text = "Feature.Moments.Tooltip.ShareFirstMomentBody",
}

local v = { following = "Feature.Moments.Label.FeedFollowing" }

local function noop() end

local function getAnalyticsFields() -- 2 equivalent calls inferred from this helper
	return {
		userId = tostring(if Players.LocalPlayer then Players.LocalPlayer.UserId else 0),
		timestamp = tostring(os.time()),
		identifier = "create_moment",
	}
end

local function useMomentsHeaderViewModel(data, flag: boolean, showHamburger: boolean)
	local tokens = useTokens()
	local deviceInsets = useDeviceInsets()
	local setDrawerVisible = useSetDrawerVisible()
	local isTvRemoteDevice = useIsTvRemoteDevice()
	local compositionLayout = useCompositionLayout()
	local statusBarHeight = useStatusBarHeight()
	local size_1400 = tokens.Size.Size_1400

	local showFtuxTooltip = data.showFtuxTooltip == true
	local localization = useLocalization(options)
	local title = localization.title
	local text = localization.text
	local feedTypeChips
	local showMyMomentsButton = false
	local size_200 = 0
	if FFlagMomentsFollowingFeed then
		local localization2 = useLocalization(v)

		local text2 = useTrendingFeedLabel()
		local onFeedTypeSelected = data.onFeedTypeSelected
		if onFeedTypeSelected ~= nil then
			local selectedFeedType = data.selectedFeedType or MomentsFeedType.Trending
			local v2 = {
				id = MomentsFeedType.Trending,
				text = text2,
				isChecked = selectedFeedType == MomentsFeedType.Trending,
				onActivated = function()
					onFeedTypeSelected(MomentsFeedType.Trending)
				end,
			}
			local v3 = {
				id = MomentsFeedType.Following,
				text = localization2.following,
				isChecked = selectedFeedType == MomentsFeedType.Following,
				onActivated = function()
					onFeedTypeSelected(MomentsFeedType.Following)
				end,
			}
			feedTypeChips = { v2, v3 }

			showMyMomentsButton = true
			if data.variant == "base" then
				size_200 = tokens.Size.Size_200
			end
		end
	end

	local onFtuxTooltipDismissed = data.onFtuxTooltipDismissed or noop
	local onCreatePressed = data.onCreatePressed or noop

	React.useEffect(function()
		if showFtuxTooltip then
			fireAnalyticsEvent(EventNames.FTUXTooltipImpression, getAnalyticsFields()) -- inferred equivalent call
		end
	end, { showFtuxTooltip })

	local onFtuxTooltipClosed = React.useCallback(function()
		fireAnalyticsEvent(EventNames.FTUXTooltipDismissed, getAnalyticsFields()) -- inferred equivalent call
		onFtuxTooltipDismissed()
	end, { onFtuxTooltipDismissed })

	local onCreateMomentButtonPressed = React.useCallback(function()
		if showFtuxTooltip then
			onFtuxTooltipClosed()
		end
		onCreatePressed()
	end, { showFtuxTooltip, onFtuxTooltipClosed, onCreatePressed })

	local onHamburgerPressed = React.useCallback(function()
		setDrawerVisible(true)
	end, { setDrawerVisible })

	local margin = compositionLayout.margin

	local headerPadding = {
		left = UDim.new(0, math.max(deviceInsets.left, margin)),
		right = UDim.new(0, math.max(deviceInsets.right, margin - size_200)),
		top = UDim.new(0, statusBarHeight),
	}
	local scrimHeight = deviceInsets.top + tokens.Size.Size_2000 + tokens.Size.Size_1600
	if feedTypeChips ~= nil then
		scrimHeight += tokens.Size.Size_800
	end

	local scrimTopOffset
	if FFlagMomentsFixFeedForDeviceSafeInsets and shouldUseDeviceSafeInsets then
		scrimTopOffset = -deviceInsets.top
	end

	return {
		layoutOrder = if flag then nil else data.layoutOrder,
		variant = data.variant,
		showFtuxTooltip = showFtuxTooltip,
		ftuxTooltipTitle = title,
		ftuxTooltipText = text,
		onCreateMomentButtonPressed = onCreateMomentButtonPressed,
		onCreateAvatarMomentPressed = if FFlagMomentsCreateAvatarPosts then data.onCreateAvatarMomentPressed else nil,

		onFtuxTooltipClosed = onFtuxTooltipClosed,
		onHamburgerPressed = onHamburgerPressed,
		onBack = data.onBack or noop,
		onClose = data.onClose or noop,
		onNavigateToTrending = data.onNavigateToTrending or noop,
		onSearch = if FFlagMomentsSearchInterface then data.onSearch else nil,
		onNavigateToMyMoments = data.onNavigateToMyMoments or noop,
		title = data.title or "",
		showTopScrim = data.showTopScrim == true,
		showInteractiveButtons = not (GetFFlagMomentsAndroidTvEnabled() and isTvRemoteDevice),
		showHamburger = showHamburger,
		showCreateButton = data.onCreatePressed ~= nil,
		showNavigationMenu = data.onNavigateToTrending ~= nil and data.onNavigateToMyMoments ~= nil,
		showMyMomentsButton = showMyMomentsButton,
		headerHeight = size_1400,
		headerPadding = headerPadding,
		titleTextStyle = tokens.Color.Content.Emphasis,
		scrimHeight = scrimHeight,
		scrimTopOffset = scrimTopOffset,
		feedTypeChips = feedTypeChips,
	}
end

return useMomentsHeaderViewModel