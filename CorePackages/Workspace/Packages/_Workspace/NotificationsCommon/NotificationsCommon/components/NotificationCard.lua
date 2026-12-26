local parent = script.Parent
local parent2 = parent.Parent
local context = parent2.context
local dependencies = require(parent2.dependencies)
local React = dependencies.React
local UIBlox = dependencies.UIBlox
local NotificationContentFrame = require(parent.NotificationContentFrame)
local useStyle = UIBlox.Core.Style.useStyle
local constants = require(parent2.constants)
local useNotificationCardData = require(context.useNotificationCardData)

local defaultCardPadding = constants.Padding.DefaultCardPadding
local DefaultContentPadding = constants.DefaultContentPadding
local DefaultCardCornerRadius = constants.DefaultCardCornerRadius

local function NotificationCard(p)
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

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundColor3 = style.Theme.BackgroundUIDefault.Color,
		BackgroundTransparency = backgroundTransparency,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = p.layoutOrder,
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
		NotificationContentFrame = React.createElement(NotificationContentFrame),
	})
end

return NotificationCard