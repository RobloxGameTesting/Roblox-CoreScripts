local parent = script:FindFirstAncestor("Components").Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local Dash = require(parent2.Dash)

local InlineElementType = require(parent.Utils.InlineElementType)

local join = Dash.join

local RenderableInlineElement = {}
RenderableInlineElement.__index = RenderableInlineElement
RenderableInlineElement.__type = InlineElementType

function RenderableInlineElement.new(element, props, mapProps)
	local self = setmetatable({}, RenderableInlineElement)
	self.props = props
	self.mapProps = mapProps or Dash.identity
	self.Element = element
	return self
end

function RenderableInlineElement:getWidth()
	return self.props.Size.Width.Offset
end

function RenderableInlineElement:split()
	return RenderableInlineElement.new(self.Element, join(self.props))
end

function RenderableInlineElement:render(id: string, layoutOrder: number)
	return React.createElement(
		self.Element,
		self.mapProps(Dash.assign(self.props, { id = id, key = tostring(layoutOrder), LayoutOrder = layoutOrder }))
	)
end

return RenderableInlineElement