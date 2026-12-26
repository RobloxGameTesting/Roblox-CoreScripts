local parent = script:FindFirstAncestor("Components").Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Dash = require(parent2.Dash)

local InlineElementType = require(parent.Utils.InlineElementType)
local RenderableInlineElement = require(parent.Components.InlineLayout.InlineLayoutElements.RenderableInlineElement)
local HardBreakElement = require(parent.Components.InlineLayout.InlineLayoutElements.HardBreakElement)
local isInlineElement = require(parent.Utils.isInlineElement)
local renderInMeasuredFrame = require(parent.Utils.renderInMeasuredFrame)

local InlineSpanElement = {}
InlineSpanElement.__index = InlineSpanElement
InlineSpanElement.__type = InlineElementType

local function getSplitPoint(elements, p: number)
	local sum = 0
	for k, element in elements do
		local width = element:getWidth()
		if p < sum + width then
			return k, p - sum
		end
		sum += width
	end
	return -1, -1
end

local function handleSplitTrailingElement(element, p, element2, p2: number, flag: boolean, flag2: boolean?) -- 1 equivalent call inferred from this helper
	local v
	local v2

	if flag then
		v2 = element2
	elseif element2.canForceSplit and flag2 then
		v, v2 = element2:split(p2, true)
	else
		v = element
		v2 = p
	end

	return v, v2
end

function InlineSpanElement.new(wrapperElement, wrapperElementProps, elements, startingIndex: number?)
	local self = setmetatable({}, InlineSpanElement)
	self.WrapperElement = wrapperElement
	self.wrapperElementProps = wrapperElementProps
	self.Elements = {}
	self.startingIndex = startingIndex or 1
	for _, element in elements do
		if not isInlineElement(element) or element == HardBreakElement then
			warn(
				"InlineSpanElement: invalid element provided. Only non inline elements, excluding HardBreakElement, are allowed."
			)
		else
			table.insert(self.Elements, element)
		end
	end
	if #self.Elements == 0 then
		warn("InlineSpanElement: no elements provided")
	end
	self.canForceSplit = #self.Elements > 0 and self.Elements[#self.Elements].canForceSplit
	return self
end

function InlineSpanElement:getWidth()
	return Dash.sum(Dash.map(self.Elements, function(element)
		return element:getWidth()
	end))
end

function InlineSpanElement:_splitChildAtIndex(splitPoint: number, p: number)
	local element = self.Elements[splitPoint]
	local parts, v = element:split(p, false)

	return parts, v, parts:getWidth() <= p
end

function InlineSpanElement:split(p: number, flag: boolean?)
	local list = {}
	local list2 = {}

	local splitPoint, v = getSplitPoint(self.Elements, p)
	if splitPoint == -1 then
		return self, nil
	end
	local v2 = splitPoint + 1

	local v3, v4, v5 = self:_splitChildAtIndex(splitPoint, v)
	if not v5 then
		v3, v4 = handleSplitTrailingElement(v3, v4, self.Elements[splitPoint], v, splitPoint > 1, flag) -- inferred equivalent call
	end

	if splitPoint > 1 then
		table.move(self.Elements, 1, splitPoint - 1, 1, list)
	end
	if v3 then
		table.insert(list, v3)

		v2 -= 1
	end
	if v4 then
		table.insert(list2, v4)
	end
	if splitPoint < #self.Elements then
		table.move(self.Elements, splitPoint + 1, #self.Elements, #list2 + 1, list2)
	end

	local inlineSpanElement = InlineSpanElement.new(
		self.WrapperElement,
		self.wrapperElementProps,
		list,
		self.startingIndex
	)
	if #list2 > 0 then
		return inlineSpanElement, (InlineSpanElement.new(self.WrapperElement, self.wrapperElementProps, list2, v2))
	end
	return inlineSpanElement, nil
end

function InlineSpanElement:trimStart()
	for i, element in self.Elements do
		local v = if element.trimStart then element:trimStart() else element
		if v == element and i == 1 then
			return self
		end
		if v ~= nil then
			local items = { v }
			table.move(self.Elements, i + 1, #self.Elements, 2, items)
			return InlineSpanElement.new(
				self.WrapperElement,
				self.wrapperElementProps,
				items,
				self.startingIndex + i - 1
			)
		end
	end
	return nil
end

function InlineSpanElement:render(id, layoutOrder: number)
	local mapped = Dash.map(self.Elements, function(element, index)
		return renderInMeasuredFrame(
			element:render(`{id}-{self.startingIndex + index - 1}`, index),
			element:getWidth(),
			index
		)
	end)
	return React.createElement(
		self.WrapperElement,
		Dash.join(self.wrapperElementProps, {
			id = id,
			LayoutOrder = layoutOrder,
		}),
		mapped
	)
end

return InlineSpanElement