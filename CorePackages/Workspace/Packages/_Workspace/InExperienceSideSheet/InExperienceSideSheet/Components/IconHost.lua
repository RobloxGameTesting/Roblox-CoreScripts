local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local parent = InExperienceSideSheet.Parent

local Chrome = require(parent.Chrome)
local React = require(parent.React)

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local StatusIndicatorVariant = Foundation.Enums.StatusIndicatorVariant
local StatusIndicator = Foundation.StatusIndicator
local View = Foundation.View

local useNotificationCount = require(InExperienceSideSheet.Hooks.useNotificationCount)

local function IconHost(props)
	local tokens = useTokens()

	local notificationCount, value = useNotificationCount(props.notification)

	return React.createElement(View, {
		tag = {
			["size-1000"] = true,
			["position-center-center anchor-center-center"] = props.centerPosition,
		},
	}, {
		IconContainer = React.createElement(
			View,
			{ tag = "size-full align-x-center align-y-center", ZIndex = 1 },
			{
				Icon = React.createElement(props.icon),
			}
		),
		NotificationBadge = if notificationCount
			then React.createElement(StatusIndicator, {
				value = value,
				variant = StatusIndicatorVariant.Emphasis,
				AnchorPoint = Vector2.new(0, 0),
				Position = UDim2.new(0, tokens.Gap.XXLarge, 0, tokens.Gap.Small),
				ZIndex = 2,
			})
			else nil,
	})
end

return IconHost