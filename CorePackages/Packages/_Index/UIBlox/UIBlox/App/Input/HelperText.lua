local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local React = require(parent4.React)
local Foundation = require(parent4.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local useStyle = require(parent3.Core.Style.useStyle)

local function HelperText(props)
	local style = useStyle()

	local captionSmall = style.Tokens.Typography.CaptionSmall
	local v
	if props.error then
		v = style.Tokens.Color.ActionAlert.Foreground
	else
		v = style.Tokens.Color.Content.Default
	end

	return React.createElement("TextLabel", {
		Text = props.text,
		TextTransparency = v.Transparency,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		BackgroundTransparency = 1,
		TextColor3 = v.Color3,
		FontFace = normalizeFontFace(captionSmall.Font),
		TextSize = captionSmall.FontSize,
		LineHeight = captionSmall.LineHeight,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = props.LayoutOrder,
	})
end

return HelperText