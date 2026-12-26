local InlineLayout = script:FindFirstAncestor("InlineLayout")
local parent = InlineLayout.Parent

local React = require(parent.React)
local InlineElementType = require(InlineLayout.Utils.InlineElementType)

local MockInlineElement = {}
MockInlineElement.__index = MockInlineElement
MockInlineElement.__type = InlineElementType

function MockInlineElement.new(width: number, canForceSplit: boolean?)
	local self = setmetatable({}, MockInlineElement)
	self.width = width
	self.canForceSplit = canForceSplit
	return self
end

function MockInlineElement:getWidth()
	return self.width
end

function MockInlineElement:split(_: number, _: boolean?)
	return MockInlineElement.new(self.width, self.canForceSplit)
end

function MockInlineElement:render(p, layoutOrder: number)
	return React.createElement("TextLabel", {
		key = tostring(layoutOrder),
		LayoutOrder = layoutOrder,
		Size = UDim2.fromOffset(self.width, 20),
		Text = `{p}`,
	})
end

local SplittableMockInlineElement = {}
SplittableMockInlineElement.__index = SplittableMockInlineElement
SplittableMockInlineElement.__type = InlineElementType

function SplittableMockInlineElement.new(width: number, canForceSplit: boolean?)
	local self = setmetatable({}, SplittableMockInlineElement)
	self.width = width
	self.canForceSplit = canForceSplit
	return self
end

function SplittableMockInlineElement:getWidth()
	return self.width
end

function SplittableMockInlineElement:split(p: number, flag: boolean?)
	local halfWidth = math.floor(self.width / 2)
	local currentHalfWidth = halfWidth
	local difference = self.width - halfWidth

	if flag and halfWidth > p then
		currentHalfWidth = p
		difference = self.width - p
	end

	local splittableMockInlineElement = SplittableMockInlineElement.new(currentHalfWidth, self.canForceSplit)
	local splittableMockInlineElement2 = SplittableMockInlineElement.new(difference, self.canForceSplit)

	return splittableMockInlineElement, splittableMockInlineElement2
end

function SplittableMockInlineElement:render(p, layoutOrder: number)
	return React.createElement("TextLabel", {
		key = tostring(layoutOrder),
		LayoutOrder = layoutOrder,
		Size = UDim2.fromOffset(self.width, 20),
		Text = `{p}`,
	})
end

return {
	MockInlineElement = MockInlineElement,
	SplittableMockInlineElement = SplittableMockInlineElement,
}