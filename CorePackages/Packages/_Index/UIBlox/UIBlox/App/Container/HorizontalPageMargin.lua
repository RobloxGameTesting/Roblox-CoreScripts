local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local Cryo = require(parent4.Cryo)
local Roact = require(parent4.Roact)
local t = require(parent4.t)

local getPageMargin = require(script.Parent.getPageMargin)

local HorizontalPageMargin = Roact.Component:extend("PageMargin")

HorizontalPageMargin.validateProps = t.interface({
	anchorPoint = t.optional(t.Vector2),

	position = t.optional(t.UDim2),

	backgroundColor3 = t.optional(t.Color3),

	backgroundTransparency = t.optional(t.number),

	layoutOrder = t.optional(t.number),

	size = t.optional(t.UDim2),

	useAutomaticSizing = t.optional(t.boolean),
	zIndex = t.optional(t.number),
})

HorizontalPageMargin.defaultProps = {
	anchorPoint = Vector2.new(0, 0),
	position = UDim2.new(),
	size = UDim2.fromScale(1, 1),
	backgroundTransparency = 0,
	layoutOrder = 0,
	useAutomaticSizing = false,
}

function HorizontalPageMargin:init()
	self.state = {}
	self.ref = Roact.createRef()
	function self.onResize(guiObject)
		if self.mounted then
			local x = guiObject.AbsoluteSize.X
			self:setState(function(p)
				local pageMargin = getPageMargin(x)
				if p.margin ~= pageMargin then
					return { margin = pageMargin }
				end
				return nil
			end)
		end
	end
end

function HorizontalPageMargin:render()
	return Roact.createElement(
		"Frame",
		{
			AnchorPoint = self.props.anchorPoint,
			AutomaticSize = self.props.useAutomaticSizing and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
			BackgroundColor3 = self.props.backgroundColor3,
			BackgroundTransparency = self.props.backgroundTransparency,
			BorderSizePixel = 0,
			Position = self.props.position,
			Size = self.props.size,
			[Roact.Change.AbsoluteSize] = self.onResize,
			[Roact.Ref] = self.ref,
			LayoutOrder = self.props.layoutOrder,
			ZIndex = self.props.zIndex,
		},
		Cryo.Dictionary.join(self.props[Roact.Children], {
			padding = Roact.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, self.state.margin),
				PaddingRight = UDim.new(0, self.state.margin),
			}),
		})
	)
end

function HorizontalPageMargin:didMount()
	self.mounted = true
	if self.ref.current then
		self.onResize(self.ref.current)
	end
end

function HorizontalPageMargin:willUnmount()
	self.mounted = false
end

return HorizontalPageMargin