local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local Foundation = require(CorePackages.Packages.Foundation)
local FoundationHeapRow = require(script.Parent.FoundationHeapRow)
local FFlagLuauHeapProfilerFoundationUI = require(script.Parent.FFlagLuauHeapProfilerFoundationUI)

local Components = script.Parent.Parent.Parent.Components
local CellLabel = require(Components.CellLabel)
local BannerButton = require(Components.BannerButton)

local LuauHeapTypes = require(script.Parent.LuauHeapTypes)

local Constants = require(script.Parent.Parent.Parent.Constants)
local LineWidth = Constants.GeneralFormatting.LineWidth
local LineColor = Constants.GeneralFormatting.LineColor

local PathEntryFrameHeight = Constants.LuauHeapFormatting.PathEntryFrameHeight
local DepthIndent = Constants.LuauHeapFormatting.DepthIndent
local ValueCellWidth = Constants.LuauHeapFormatting.ValueCellWidth
local CellPadding = Constants.LuauHeapFormatting.CellPadding
local ValuePadding = Constants.LuauHeapFormatting.ValuePadding

local LuauHeapViewPathEntry = Roact.PureComponent:extend("LuauHeapViewPathEntry")

function LuauHeapViewPathEntry:init()
	self.state = { expanded = false }

	function self.onButtonPress()
		self:setState(function(p)
			return {
				expanded = not p.expanded,
			}
		end)
	end
end

function LuauHeapViewPathEntry:renderChildren(list)
	if FFlagLuauHeapProfilerFoundationUI then
		local children = {}
		if self.state.expanded and list then
			for layoutOrder, name in list do
				children[layoutOrder] = Roact.createElement(FoundationHeapRow, {
					tokens = self.props.tokens,
					name = name,
					depth = self.props.depth + 1,
					reserveChevron = true,
					hasDivider = false,
					layoutOrder = layoutOrder,
				})
			end
		end
		return children
	end
	local children = {}

	local xOffset = 2 * DepthIndent + CellPadding

	if self.state.expanded and list and #list then
		for layoutOrder, text in ipairs(list) do
			children[layoutOrder] = Roact.createElement(CellLabel, {
				text = text,
				layoutOrder = layoutOrder,
				size = UDim2.new(UDim.new(1, -xOffset), UDim.new(0, PathEntryFrameHeight)),
				pos = UDim2.new(0, xOffset, 0, 0),
			})
		end
	end

	return children
end

function LuauHeapViewPathEntry:render()
	if FFlagLuauHeapProfilerFoundationUI then
		local isExpandable = #self.props.data > 0

		return Roact.createElement(Foundation.View, {
			tag = "col size-full-0 auto-y",
			Size = self.props.size,
			LayoutOrder = self.props.layoutOrder,
		}, {
			Row = Roact.createElement(FoundationHeapRow, {
				tokens = self.props.tokens,
				name = self.props.name,
				depth = self.props.depth,
				reserveChevron = true,
				isExpandable = isExpandable,
				isExpanded = self.state.expanded,
				onActivated = if isExpandable then self.onButtonPress else nil,
				layoutOrder = -1,
			}),
			Children = Roact.createFragment(self:renderChildren(self.props.data)),
		})
	end
	local props = self.props

	local size = props.size or UDim2.new(1, 0, 0, PathEntryFrameHeight)
	local layoutOrder = props.layoutOrder or 0
	local name = props.name
	local data = props.data

	local inset = props.depth * DepthIndent

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		AutomaticSize = Enum.AutomaticSize.Y,
	}, {
		layout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		button = Roact.createElement(BannerButton, {
			size = UDim2.new(1, 0, 0, PathEntryFrameHeight),
			inset = inset,
			isExpanded = self.state.expanded,
			isExpandable = #data ~= 0,
			onButtonPress = self.onButtonPress,
			layoutOrder = -1,
		}, {
			name = Roact.createElement(CellLabel, {
				text = name,
				size = UDim2.new(UDim.new(1, -inset), UDim.new(1, 0)),
				pos = UDim2.new(0, CellPadding + inset, 0, 0),
			}),
		}),
		children = Roact.createFragment(self:renderChildren(data)),
	})
end

return LuauHeapViewPathEntry