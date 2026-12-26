local StreamNotifications = script:FindFirstAncestor("StreamNotifications")
local parent = StreamNotifications.Parent
local React = require(parent.React)
local constants = require(StreamNotifications.constants)
local ReactOtter = require(parent.ReactOtter)
local SharedFlags = require(parent.SharedFlags)

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local DarkTheme = UIBlox.App.Style.Themes.DarkTheme

local StreamNotificationDropdownExperimentation = require(StreamNotifications.StreamNotificationDropdownExperimentation)
local NotificationsCommon = require(parent.NotificationsCommon)
local NotificationCard = NotificationsCommon.NotificationCard
local NotificationHelper = NotificationsCommon.NotificationHelper
local NotificationCardProvider = NotificationsCommon.NotificationCardProvider
local marshalStreamNotificationData = NotificationHelper.marshalStreamNotificationData

local useImpressionsTagger = require(parent.Impressions).useImpressionsTagger

local FFlagStreamNotificationImpressionLogging = SharedFlags.FFlagStreamNotificationImpressionLogging

local options = {
	stiffness = 207,
	damping = 24,
	mass = 1,
}

local function StreamNotificationAnimationWrapper(props)
	local style = useStyle()
	local dropdownEnabled = StreamNotificationDropdownExperimentation.getDropdownEnabled()
	local marshalStreamNotificationData2 = marshalStreamNotificationData(props.notification)
	local ref = React.useRef(nil)

	local state, setState = React.useState(0)
	local animatedBinding, fn = ReactOtter.useAnimatedBinding({
		dismissHeight = 1,
		transparency = 1,
		collapsedHeight = if props.collapsed then 0 else 1,
		collapsedWidth = if props.collapsed then 1 else 0,
	}, function()
		if props.notification.dismiss then
			props.finishDismissNotification(props.notification.id)
		end
	end)

	React.useEffect(function()
		fn({
			dismissHeight = ReactOtter.spring(if props.notification.dismiss then 0 else 1, options),
			transparency = ReactOtter.spring(if props.notification.dismiss then 0 else 1, options),
			collapsedHeight = ReactOtter.spring(if props.collapsed then 0 else 1, options),
			collapsedWidth = ReactOtter.spring(if props.collapsed then 1 else 0, options),
		})
	end, { props.notification.dismiss, props.collapsed })

	local function fn2(guiObject)
		if props.onHeightChange then
			props.onHeightChange(props.layoutOrder, guiObject.AbsoluteSize.Y)
		end
	end

	local function fn3(guiObject)
		if props.notification.dismiss ~= true then
			local y = guiObject.AbsoluteSize.Y + (dropdownEnabled and 0 or constants.DefaultPadding)
			setState(y)
		end
	end

	local v = 0
	local v2 = 0
	if not dropdownEnabled then
		v = constants.DefaultPadding * 2
		if props.layoutOrder == 2 then
			v2 = constants.DefaultPadding * 2
		elseif props.layoutOrder == 3 then
			v2 = constants.DefaultPadding * 4
		elseif props.layoutOrder >= 4 then
			v2 = constants.DefaultPadding * 6
		end
	end

	if FFlagStreamNotificationImpressionLogging then
		useImpressionsTagger(ref, props.impressionsTag, props.impressionIndex)
	end

	return React.createElement("Frame", {
		ref = ref,
		Size = animatedBinding:map(function(data): UDim2
			if props.layoutOrder == 1 and props.collapsed then
				return UDim2.new(
					1,
					-(v + v2 * data.collapsedWidth),
					0,
					data.collapsedHeight * data.dismissHeight * state
						+ (dropdownEnabled and 0 or constants.DefaultPadding)
				)
			end
			return UDim2.new(
				1,
				-(v + v2 * data.collapsedWidth),
				0,
				data.collapsedHeight * data.dismissHeight * state
			)
		end),
		BackgroundTransparency = 1,

		ClipsDescendants = if props.layoutOrder ~= 1 and props.collapsed then true else false,
		LayoutOrder = props.layoutOrder or 1,
		ZIndex = if props.layoutOrder then -props.layoutOrder else 1,
	}, {
		DismissFrame = React.createElement("Frame", {
			Size = animatedBinding:map(function(value)
				return UDim2.new(1, 0, 0, value.dismissHeight * state)
			end),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			LayoutOrder = props.layoutOrder,
			[React.Change.AbsoluteSize] = fn2,
		}, {
			FadeFrame = React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundColor3 =
					if style.theme == DarkTheme then style.Theme.Overlay.Color else style.Theme.BackgroundMuted.Color,
				BackgroundTransparency = animatedBinding:map(function(value)
					return value.transparency
				end),
				ZIndex = 2,
				Position = UDim2.fromScale(0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0),
			}, {}),
			InnerFrame = React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, 0, 0, 0),
				BackgroundTransparency = 1,
				ZIndex = 1,
				Position = UDim2.fromScale(0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0),
				[React.Change.AbsoluteSize] = fn3,
			}, {
				React.createElement(NotificationCardProvider, {
					notificationPayload = props.notification,
					state = marshalStreamNotificationData2.state,
					isCompact = false,
					readOnly = if props.collapsed then true else false,
					handleActions = props.handleActions,
					openMetaActions = props.openMetaActions,
				}, {
					NotificationCard = React.createElement(NotificationCard, {
						isHover = false,
						layoutOrder = props.layoutOrder,
					}),
				}),
			}),
		}),
	})
end

return StreamNotificationAnimationWrapper