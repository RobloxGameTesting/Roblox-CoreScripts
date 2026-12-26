local parent = script:FindFirstAncestor("Components").Parent
local parent2 = parent.Parent
local InlineLayoutElements = script:FindFirstAncestor("InlineLayoutElements")

local Foundation = require(parent2.Foundation)
local Dash = require(parent2.Dash)

local RenderableInlineElement = require(InlineLayoutElements.RenderableInlineElement)
local Image = Foundation.Image

local ImageElement = {}

local function mapProps(props)
	return Dash.omit(props, { "id" })
end

function ImageElement.new(p)
	return RenderableInlineElement.new(Image, p, mapProps)
end

return ImageElement