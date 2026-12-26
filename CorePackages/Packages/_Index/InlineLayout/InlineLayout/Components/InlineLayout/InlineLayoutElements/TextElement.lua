local parent = script:FindFirstAncestor("Components").Parent
local parent2 = parent.Parent
local InlineLayoutElements = script:FindFirstAncestor("InlineLayoutElements")

local Dash = require(parent2.Dash)
local Foundation = require(parent2.Foundation)

local BaseTextElement = require(InlineLayoutElements.BaseTextElement)
local Text = Foundation.Text

local TextElement = {}

function mapProps(props)
	return Dash.join(Dash.omit(props, { "id", "EngineTags" }), {
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
end

function TextElement.new(p)
	return BaseTextElement.new(Text, p, mapProps)
end

return TextElement