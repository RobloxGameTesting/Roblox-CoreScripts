local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent

local Cryo = require(parent.Cryo)
local InlineLayout = require(parent.InlineLayout)
local TextElement = InlineLayout.Components.InlineLayoutElements.TextElement

local Types = require(InlineRichText.Types)

local function TextSpanRenderer(p, p2)
	local result = p2.processChildren(p, p2)
	return Cryo.List.map(result, function(p, layoutOrder)
		return TextElement.new({
			LayoutOrder = layoutOrder,
			EngineTags = p.engineTags,
			Text = p.text,
			fontStyle = p2.styles.fontStyle,
			textStyle = p2.styles.textStyle,
		})
	end)
end

return TextSpanRenderer