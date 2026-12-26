local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local useLocalization = require(parent.Localization).Hooks.useLocalization
local FlyoutAlternateEntryPoint = require(script.Parent.FlyoutAlternateEntryPoint)
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local UIBlox = require(parent.UIBlox)
local withTooltip = UIBlox.App.Dialog.TooltipV2.withTooltip
local TooltipOrientation = UIBlox.App.Dialog.Enum.TooltipOrientation
local FlyoutTooltipManager = require(script.Parent.Parent.FlyoutTooltipManager)
local FlyoutAnalytics = require(script.Parent.Parent.Analytics.FlyoutAnalytics)
local useOpenFlyoutSidePanel = require(script.Parent.Parent.Hooks.useOpenFlyoutSidePanel)
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local getTestId = RoactUtils.getTestId
local StatusIndicator = Foundation.StatusIndicator
local StatusIndicatorVariant = Foundation.Enums.StatusIndicatorVariant
local useTokens = Foundation.Hooks.useTokens

local FFlagLuaAppFixNotificationBadgeCountsSync = require(parent.SharedFlags).FFlagLuaAppFixNotificationBadgeCountsSync
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore = require(parent.SharedFlags).FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore

local useFriendRequestsBadgeCount = if FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore
	then require(script.Parent.Parent.Hooks.useFriendRequestsBadgeCount)
	else nil

local function getTotalNotificationCount(data, p: number, p2: number, friendRequestsBadgeCount: number?)
	local totalNotificationCount = 0
	if data.MorePageSettings and data.MorePageSettings > 0 then
		totalNotificationCount += data.MorePageSettings
	end

	if
		FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore
		and friendRequestsBadgeCount
		and friendRequestsBadgeCount > 0
	then
		totalNotificationCount += friendRequestsBadgeCount
	end
	if FFlagLuaAppFixNotificationBadgeCountsSync then
		if not FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore and p > 0 then
			totalNotificationCount += p
		end
		if p2 > 0 then
			totalNotificationCount += p2
		end
	else
		if
			not FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore
			and data.MorePageFriends
			and data.MorePageFriends > 0
		then
			totalNotificationCount += data.MorePageFriends
		end
		if data.MorePageMessages and data.MorePageMessages > 0 then
			totalNotificationCount += data.MorePageMessages
		end
	end
	return totalNotificationCount
end

local function FlyoutHamburgerButton(props)
	local data = useSelector(function(p)
		return p.NotificationBadgeCounts or {}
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

	local friendRequestsBadgeCount
	if FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore then
		friendRequestsBadgeCount = useFriendRequestsBadgeCount(
			if FFlagLuaAppFixNotificationBadgeCountsSync then result else data.MorePageFriends or 0
		)
	end

	local totalNotificationCount = getTotalNotificationCount(
		data,
		result,
		result2,
		friendRequestsBadgeCount
	)
	local tokens = useTokens()

	local openFlyoutSidePanel = useOpenFlyoutSidePanel(props.titleText)

	local state, setState = React.useState(FlyoutTooltipManager:isTooltipActive())
	local localization = useLocalization({ itemName = "CommonUI.Features.Label.More" })
	local localization2 = useLocalization({
		title = { "Feature.FlyoutSidePanel.Label.TooltipTitle", itemName = localization.itemName },
		body = "Feature.FlyoutSidePanel.Label.TooltipBody",
	})
	local v, v2
	if state then
		v = {
			active = true,
			guiTarget = CoreGui,
			DisplayOrder = 10,
			preferredOrientation = TooltipOrientation.Top,
		}
		v2 = {
			headerText = localization2.title,
			bodyText = localization2.body,
			textAlignment = Enum.TextXAlignment.Left,
			useLargeDropShadow = false,
			headerRichText = true,
		}
	end

	local callback = React.useCallback(function(_)
		if state then
			setState(false)
			FlyoutAnalytics.onFlyoutTooltipDismissed({ source = "click" })
		end
	end, { state })

	React.useEffect(function()
		local inputBeganConnection
		if state then
			local tooltipCount = FlyoutTooltipManager:getTooltipCount()
			FlyoutAnalytics.onFlyoutTooltipShown({ count = tooltipCount })
			inputBeganConnection = UserInputService.InputBegan:Connect(callback)
		end
		return function()
			if inputBeganConnection then
				inputBeganConnection:Disconnect()
				inputBeganConnection = nil
			end
		end
	end, { state, callback })

	local udim
	if props.isAlternateEntryPointEnabled then
		udim = UDim2.new(1, 0, 0, tokens.Size.Size_100)
	elseif props.isIconCentered then
		udim = UDim2.new(1, -tokens.Size.Size_100, 0, tokens.Size.Size_150)
	else
		udim = UDim2.new(1, -tokens.Size.Size_200, 0, tokens.Size.Size_150)
	end

	local udim_2 = if props.isIconCentered then UDim2.new(0.5, 0, 0.5, 0) else UDim2.new(0, 0, 0.5, 0)
	local vector2 = if props.isIconCentered then Vector2.new(0.5, 0.5) else Vector2.new(0, 0.5)

	return React.createElement("TextButton", {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		Size = UDim2.fromOffset(tokens.Size.Size_900, tokens.Size.Size_1000),
		Selectable = props.selectable,
		[React.Event.Activated] = openFlyoutSidePanel,
		[React.Tag] = if FFlagLuaAppAddTestIdsForArrow then getTestId("core-ui-flyout-hamburger") else nil,
		ref = props.buttonRef,
	}, {
		StatusIndicatorContainer = if totalNotificationCount > 0
			then React.createElement(Foundation.View, {
				Position = udim,
				AnchorPoint = Vector2.new(1, 0),
				tag = "auto-xy padding-xxsmall radius-circle bg-surface-0",
				ZIndex = 2,
			}, {
				StatusIndicator = React.createElement(StatusIndicator, {
					variant = StatusIndicatorVariant.Emphasis,
				}),
			})
			else nil,

		HamburgerButton = React.createElement(Foundation.View, {
			Position = udim_2,
			AnchorPoint = vector2,
			tag = "auto-xy",
		}, {
			Hamburger = if props.isAlternateEntryPointEnabled
				then React.createElement(FlyoutAlternateEntryPoint)
				else React.createElement(Icon, {
					name = BuilderIcons.Icon.ThreeBarsHorizontal,
					size = IconSize.Large,
				}),
			Tooltip = if state
				then withTooltip(v2, v, function(p)
					return React.createElement("Frame", {
						Visible = false,
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						[React.Change.AbsolutePosition] = p,
						[React.Change.AbsoluteSize] = p,
					})
				end)
				else nil,
		}),
	})
end

return FlyoutHamburgerButton