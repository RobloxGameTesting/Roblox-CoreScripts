local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local Foundation = require(CorePackages.Packages.Foundation)

local Components = script.Parent.Parent.Parent.Components
local CellLabel = require(Components.CellLabel)
local BannerButton = require(Components.BannerButton)

local LuauHeapTypes = require(script.Parent.LuauHeapTypes)
local FoundationHeapRow = require(script.Parent.FoundationHeapRow)
local FFlagLuauHeapProfilerFoundationUI = require(script.Parent.FFlagLuauHeapProfilerFoundationUI)

local Constants = require(script.Parent.Parent.Parent.Constants)
local LineWidth = Constants.GeneralFormatting.LineWidth
local LineColor = Constants.GeneralFormatting.LineColor

local RefEntryFrameHeight = Constants.LuauHeapFormatting.RefEntryFrameHeight
local DepthIndent = Constants.LuauHeapFormatting.DepthIndent
local ValueCellWidth = Constants.LuauHeapFormatting.ValueCellWidth
local CellPadding = Constants.LuauHeapFormatting.CellPadding
local ValuePadding = Constants.LuauHeapFormatting.ValuePadding

local LuauHeapViewPathEntry = require(script.Parent.LuauHeapViewPathEntry)

local LuauHeapViewRefEntry = Roact.PureComponent:extend("LuauHeapViewRefEntry")

local function BorderedCellLabel(props)
	return Roact.createFragment({
		Label = Roact.createElement(CellLabel, {
			text = props.text,
			size = props.size,
			pos = props.pos,
			richText = true,
		}),
		LeftBorder = Roact.createElement("Frame", {
			Size = UDim2.new(UDim.new(0, LineWidth), props.size.Y),
			Position = UDim2.fromOffset(-ValuePadding, 0) + props.pos,
			AnchorPoint = Vector2.new(0, 0),
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		}),
	})
end

function LuauHeapViewRefEntry:init()
	self.state = { expanded = false }

	function self.onButtonPress()
		self:setState(function(p)
			return {
				expanded = not p.expanded,
			}
		end)
	end
end

function LuauHeapViewRefEntry:renderValues(texts)
	local children = {}
	local udim = UDim2.new(ValueCellWidth, -ValuePadding, 0, RefEntryFrameHeight)
	local udim_2 = UDim2.new(1 - ValueCellWidth * #texts, ValuePadding, 0, 0)
	for i, text in texts do
		local text2 = tostring(i)
		children[text2] = Roact.createElement(BorderedCellLabel, {
			text = tostring(text),
			size = udim,
			pos = udim_2 + UDim2.fromScale(ValueCellWidth * (i - 1), 0),
		})
	end
	return children
end

function LuauHeapViewRefEntry:renderChildren(paths)
	local children = {}

	if self.state.expanded and paths and #paths then
		for layoutOrder, path in ipairs(paths) do
			children[layoutOrder] = Roact.createElement(LuauHeapViewPathEntry, {
				tokens = self.props.tokens,
				layoutOrder = layoutOrder,
				depth = 1,
				name = `Path #{layoutOrder}`,
				data = path,
			})
		end
	end

	return children
end

function LuauHeapViewRefEntry:render()
	if FFlagLuauHeapProfilerFoundationUI then
		local data = self.props.data
		local isExpandable = data.Paths ~= nil and #data.Paths > 0
		return Roact.createElement(Foundation.View, {
			tag = "col size-full-0 auto-y",
			Size = self.props.size,
			LayoutOrder = self.props.layoutOrder,
		}, {
			Row = Roact.createElement(FoundationHeapRow, {
				tokens = self.props.tokens,
				name = data.Name,
				values = { `{data.Count}`, `{data.Instances}` },
				reserveChevron = true,
				isExpandable = isExpandable,
				isExpanded = self.state.expanded,
				onActivated = if isExpandable then self.onButtonPress else nil,
				layoutOrder = -1,
			}),
			Children = Roact.createFragment(self:renderChildren(data.Paths)),
		})
	end
	local props = self.props

	local size = props.size or UDim2.new(1, 0, 0, RefEntryFrameHeight)
	local layoutOrder = props.layoutOrder or 0
	local data = props.data

	local texts = { `{data.Count}`, `{data.Instances}` }

	local udim = UDim.new(1 - ValueCellWidth * #texts, 0)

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
			size = UDim2.new(1, 0, 0, RefEntryFrameHeight),
			inset = 0,
			isExpanded = self.state.expanded,
			isExpandable = data.Paths and #data.Paths ~= 0,
			onButtonPress = self.onButtonPress,
			layoutOrder = -1,
		}, {
			name = Roact.createElement(CellLabel, {
				text = data.Name,
				size = UDim2.new(udim, UDim.new(1, 0)),
				pos = UDim2.new(0, CellPadding, 0, 0),
			}),
			values = Roact.createFragment(self:renderValues(texts)),
		}),
		children = Roact.createFragment(self:renderChildren(data.Paths)),
	})
end

return LuauHeapViewRefEntry