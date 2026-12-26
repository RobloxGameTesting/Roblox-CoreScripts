local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo

local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local useStyle = UIBlox.Core.Style.useStyle

local v = { bodyText = "" }

local function Label(p)
	local joined = Cryo.Dictionary.join(v, p)
	local style = useStyle()
	local joinedStyle = joined.style or style

	local size_100 = joinedStyle.Tokens.Size.Size_100
	local size_150 = joinedStyle.Tokens.Size.Size_150
	local size_300 = joinedStyle.Tokens.Size.Size_300

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = joined.backgroundColor3 or joinedStyle.Theme.BackgroundDefault.Color,
		BackgroundTransparency = joined.backgroundTransparency or joinedStyle.Theme.BackgroundDefault.Transparency,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 0, joinedStyle.Tokens.Size.Size_500),

		LayoutOrder = joined.layoutOrder,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, size_100),
		}),
		ContentPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, size_100),
			PaddingRight = UDim.new(0, size_150),
			PaddingBottom = UDim.new(0, size_100),
			PaddingTop = UDim.new(0, size_100),
		}),
		UICorner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, joinedStyle.Tokens.Radius.Small),
		}),
		IconImage = if joined.iconImage
			then React.createElement(ImageSetLabel, {
				Size = UDim2.new(0, size_300, 0, size_300),
				BackgroundTransparency = 1,
				Image = joined.iconImage,
				ImageColor3 = joined.imageColor3 or joinedStyle.Theme.IconEmphasis.Color,
				ImageTransparency = joined.imageTransparency or joinedStyle.Theme.IconEmphasis.Transparency,
				LayoutOrder = 1,
			})
			else nil,

		BodyText = React.createElement("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			FontFace = normalizeFontFace(joinedStyle.Tokens.Typography.BodyLarge.Font),
			LayoutOrder = 2,
			Size = UDim2.new(0, 0, 1, 0),
			Text = joined.bodyText,
			TextColor3 = joined.bodyTextColor3 or joinedStyle.Theme.TextEmphasis.Color,
			TextSize = joinedStyle.Tokens.FontSize.FontSize_250,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
		}),
	})
end

return memo(Label)