local parent = script.Parent

local parent2 = parent.Parent
local constants = require(parent2.constants)
local dependencies = require(parent2.dependencies)
local context = parent2.context
local kind = require(parent2.type)
local NotificationActionsFrame = require(parent.NotificationActionsFrame)
local NotificationContentFrame = require(parent.NotificationContentFrame)
local useNotificationCardData = require(context.useNotificationCardData)
local useNotificationCardState = require(context.useNotificationCardState)

local UIBlox = dependencies.UIBlox

local parent3 = parent2.Parent
local React = require(parent3.React)

local useStyle = UIBlox.Core.Style.useStyle
local Interactable = UIBlox.Core.Control.Interactable

local defaultCardPadding = constants.Padding.DefaultCardPadding
local DefaultContentPadding = constants.DefaultContentPadding
local DefaultCardCornerRadius = constants.DefaultCardCornerRadius

local function NotificationCard(props)
	local notificationCardData = useNotificationCardData()
	local cardSize = notificationCardData.cardSize
	local backgroundTransparency
	if notificationCardData.cardTransparency then
		backgroundTransparency = notificationCardData.cardTransparency
	else
		backgroundTransparency = constants.CardTransparency.Default
	end
	local cardPadding = if cardSize and cardSize.cardPadding then cardSize.cardPadding else defaultCardPadding
	local style = useStyle()

	local handleActions = notificationCardData.handleActions
	local notificationCardState = useNotificationCardState("textBody")
	local v = notificationCardState and notificationCardState[1]
	return React.createElement(Interactable, {
		AutoButtonColor = false,
		BackgroundColor3 = style.Theme.BackgroundUIDefault.Color,
		BackgroundTransparency = backgroundTransparency,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		onStateChanged = function() end,
		Size = UDim2.new(1, 0, 0, 0),
		[React.Event.Activated] = function()
			if handleActions and v then
				handleActions(v)
			end
		end,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = DefaultCardCornerRadius }),
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, DefaultContentPadding),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		UIPadding = React.createElement("UIPadding", {
			PaddingBottom = UDim.new(0, cardPadding),
			PaddingLeft = UDim.new(0, cardPadding),
			PaddingRight = UDim.new(0, cardPadding),
			PaddingTop = UDim.new(0, cardPadding),
		}),
		NotificationContentFrame = React.createElement(NotificationContentFrame, {
			showHoldButton = props.showHoldButton,
			shouldAutoFocus = props.shouldAutoFocus,
			holdProgress = props.holdProgress,
		}),
		NotificationActionsFrame = React.createElement(NotificationActionsFrame, {
			shouldAutoFocus = props.shouldAutoFocus,
		}),
	})
end

return NotificationCard