local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local core = parent3.Core
local parent4 = parent3.Parent

local React = require(parent4.React)
local Foundation = require(parent4.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local Images = require(parent2.ImageSet.Images)

local ImageSetComponent = require(core.ImageSet.ImageSetComponent)
local useStyle = require(core.Style.useStyle)
local Fonts = require(parent2.Style.Fonts)

local function renderStatItem(props, key, text, style)
	local tokens = style.Tokens
	local font = style.Font
	local textSize = font.BaseSize * font.Body.RelativeSize
	local maxTextSize = textSize + tokens.Size.Size_200

	local size_50 = tokens.Size.Size_50
	local size_400 = tokens.Size.Size_400
	local default = tokens.Color.Content.Default
	local contentDefault = tokens.Color.Content.Default

	return React.createElement("Frame", props, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, size_50),
		}),
		Icon = React.createElement(ImageSetComponent.Label, {
			Size = UDim2.fromOffset(size_400, size_400),
			Image = Images[key],
			BackgroundTransparency = 1,
			ImageTransparency = default.Transparency,
			ImageColor3 = default.Color3,
			LayoutOrder = 1,
			AnchorPoint = Vector2.new(0, 0.5),
		}),
		Label = React.createElement("TextLabel", {
			Size = UDim2.fromScale(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			Text = text,
			FontFace = normalizeFontFace(font.Body.Font),
			TextSize = textSize,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextWrapped = false,
			TextColor3 = contentDefault.Color3,
			TextTransparency = contentDefault.Transparency,
			LayoutOrder = 2,
		}, {
			UISizeConstraint = React.createElement("UISizeConstraint", {
				MaxSize = Vector2.new(tokens.Size.Size_1400, math.huge),
			}),
			UiTextSizeConstraint = React.createElement("UITextSizeConstraint", {
				MaxTextSize = maxTextSize,
			}),
		}),
	})
end

local function StatGroup(props)
	local style = useStyle()

	local size_200 = style.Tokens.Size.Size_200

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, size_200),
		}),
		RatingStats = renderStatItem({
			Size = UDim2.fromScale(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
		}, "icons/status/games/rating_small", props.ratingText, style),

		PlayingStats = if props.playingText ~= nil
			then renderStatItem({
				Size = UDim2.fromScale(0, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				LayoutOrder = 2,
			}, "icons/status/games/people-playing_small", props.playingText, style)
			else nil,
	})
end

return StatGroup