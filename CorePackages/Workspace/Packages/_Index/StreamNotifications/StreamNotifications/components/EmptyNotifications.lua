local StreamNotifications = script:FindFirstAncestor("StreamNotifications")
local parent = StreamNotifications.Parent
local constants = require(StreamNotifications.constants)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local function EmptyNotifications()
	local style = useStyle()
	local tokens = useTokens()
	local fontFace = normalizeFontFace(tokens.Typography.TitleLarge.Font)
	local fontSize = tokens.Typography.TitleLarge.FontSize
	local localization = useLocalization({ emptyText = constants.Text.EmptyKey })

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.XY,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, constants.DefaultPadding),
		}),
		React.createElement("TextLabel", {
			Text = localization and localization.emptyText,
			LayoutOrder = 2,
			FontFace = fontFace,
			TextSize = fontSize,
			BackgroundTransparency = 1,
			TextColor3 = style.Theme.TextDefault.Color,
			Size = UDim2.new(1, 0, 0, constants.EmptyNotifications.LabelHeight),
			[React.Tag] = FFlagLuaAppAddTestIdsForArrow and "data-testid=--stream-notifications-empty-text" or nil,
		}),
	})
end

return EmptyNotifications