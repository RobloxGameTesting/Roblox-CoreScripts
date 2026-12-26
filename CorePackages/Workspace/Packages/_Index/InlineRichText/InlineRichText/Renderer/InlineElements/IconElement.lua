local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent

local Cryo = require(parent.Cryo)
local InlineLayout = require(parent.InlineLayout)
local Foundation = require(parent.Foundation)

local RenderableInlineElement = InlineLayout.Components.InlineLayoutElements.RenderableInlineElement
local Icon = Foundation.Icon

local IconElement = {}

local function mapProps(props)
	return Cryo.Dictionary.omit(props, "id", "Size")
end

function IconElement.new(icon)
	return RenderableInlineElement.new(
		Icon,
		Cryo.Dictionary.join(icon, {
			Size = UDim2.fromOffset(icon.size, icon.size),
		}),
		mapProps
	)
end

return IconElement