local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local Foundation = require(CorePackages.Packages.Foundation)

local Components = script.Parent.Parent.Parent.Components
local CellLabel = require(Components.CellLabel)
local BannerButton = require(Components.BannerButton)
local Tooltip = require(Components.Tooltip)

local LuauHeapTypes = require(script.Parent.LuauHeapTypes)
local FoundationHeapRow = require(script.Parent.FoundationHeapRow)
local formatHeapComparisonValue = require(script.Parent.formatHeapComparisonValue)
local FFlagLuauHeapProfilerFoundationUI = require(script.Parent.FFlagLuauHeapProfilerFoundationUI)

local Constants = require(script.Parent.Parent.Parent.Constants)
local LineWidth = Constants.GeneralFormatting.LineWidth
local LineColor = Constants.GeneralFormatting.LineColor

local GraphEntryFrameHeight = Constants.LuauHeapFormatting.GraphEntryFrameHeight
local DepthIndent = Constants.LuauHeapFormatting.DepthIndent
local ValueCellWidth = Constants.LuauHeapFormatting.ValueCellWidth
local CellPadding = Constants.LuauHeapFormatting.CellPadding
local ValuePadding = Constants.LuauHeapFormatting.ValuePadding

local LuauHeapViewEntry = Roact.PureComponent:extend("LuauHeapViewEntry")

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

function LuauHeapViewEntry:init()
	self.state = {
		expanded = self.props.depth == 0,
		expandedEllipsis = false,
		showTooltip = false,
		tooltipPos = UDim2.fromOffset(0, 0),
	}
	if FFlagLuauHeapProfilerFoundationUI then
		self.state.nameSize = Vector2.zero
		self.state.nameTruncated = false

		function self.updateNameFits()
			local nameLabel = self.nameLabel

			if
				not nameLabel
				or self.state.nameSize.X <= 0
				or math.abs(nameLabel.AbsoluteSize.X - self.state.nameSize.X) > 1
			then
				return
			end
			local nameTruncated = not nameLabel.TextFits
			if nameTruncated ~= self.state.nameTruncated then
				self:setState({ nameTruncated = nameTruncated })
			end
		end

		function self.onNameSizeChanged(guiObject)
			if guiObject.AbsoluteSize ~= self.state.nameSize then
				self:setState({ nameSize = guiObject.AbsoluteSize })
			end
		end

		function self.onNameRefChanged(nameLabel)
			if self.nameFitsConnection then
				self.nameFitsConnection:Disconnect()
				self.nameFitsConnection = nil
			end

			self.nameLabel = nameLabel

			if nameLabel then
				self.nameFitsConnection = nameLabel.Changed:Connect(function(kind: string)
					if kind == "TextFits" or kind == "AbsoluteSize" or kind == "TextBounds" then
						self.updateNameFits()
					end
				end)

				self.updateNameFits()
			end
		end
	end

	function self.onButtonPress()
		self:setState(function(p)
			return {
				expanded = not p.expanded,
			}
		end)
	end

	function self.onExpandEllipsis()
		self:setState({ expandedEllipsis = true })
	end

	function self.onMouseEnter(_, xOffset, yOffset)
		self:setState({
			showTooltip = true,
			tooltipPos = UDim2.fromOffset(xOffset, yOffset),
		})
	end

	function self.onMouseMove(_, xOffset, yOffset)
		self:setState({
			showTooltip = true,
			tooltipPos = UDim2.fromOffset(xOffset, yOffset),
		})
	end

	function self.onMouseLeave()
		self:setState({ showTooltip = false })
	end
end

function LuauHeapViewEntry:willUnmount()
	if self.nameFitsConnection then
		self.nameFitsConnection:Disconnect()
	end
end

function LuauHeapViewEntry:didUpdate()
	if FFlagLuauHeapProfilerFoundationUI then
		self.updateNameFits()
	end
end

function LuauHeapViewEntry:renderChildren(children, children2)
	if not self.state.expanded then
		return {}
	end

	local flag = #children ~= 0 or children2 ~= nil and #children2 ~= 0

	if not flag then
		return {}
	end

	local children3 = {}
	local totalSize = self.props.data.TotalSize

	local depth = self.props.depth + 1

	local sum = 0
	local sum2 = 0

	local i = 0

	local function getCompareInfo(child) -- 1 equivalent call inferred from this helper
		if children2 then
			for _, child2 in ipairs(children2) do
				if child.Name == child2.Name then
					return child2
				end
			end
		end
		return nil
	end

	for _, child in ipairs(children) do
		local compareInfo = getCompareInfo(child) -- inferred equivalent call
		if child.TotalSize <= 128 and #children > 4 and not self.state.expandedEllipsis then
			sum += child.TotalSize

			if compareInfo then
				sum2 += compareInfo.TotalSize
			end
		else
			i += 1

			children3[i] = Roact.createElement(LuauHeapViewEntry, {
				tokens = self.props.tokens,
				layoutOrder = totalSize - child.TotalSize,
				depth = depth,
				data = child,
				compare = compareInfo,
			})
		end
	end

	if sum > 0 then
		i += 1

		children3[i] = Roact.createElement(LuauHeapViewEntry, {
			tokens = self.props.tokens,
			layoutOrder = totalSize,
			depth = depth,
			data = {
				Size = sum,
				TotalSize = sum,
				Name = "...",
				Children = {},
			},
			compare = if children2
				then {
					Size = sum2,
					TotalSize = sum2,
					Name = "...",
					Children = {},
				}
				else nil,

			customButtonPress = self.onExpandEllipsis,
		})
	end

	if children2 then
		for _, compare in ipairs(children2) do
			local found = false

			for _, child in ipairs(children) do
				if child.Name == compare.Name then
					found = true
					break
				end
			end

			if found then
				continue
			end

			local data = {
				Size = 0,
				TotalSize = 0,
				["Name"] = compare.Name,
				Source = compare.Source,
				Children = {},
			}
			i += 1

			children3[i] = Roact.createElement(LuauHeapViewEntry, {
				tokens = self.props.tokens,
				layoutOrder = totalSize,
				depth = depth,
				data = data,
				compare = compare,
			})
		end
	end

	return children3
end

function LuauHeapViewEntry:renderValues(texts)
	local children = {}
	local udim = UDim2.new(ValueCellWidth, -ValuePadding, 0, GraphEntryFrameHeight)
	local udim_2 = UDim2.new(1 - ValueCellWidth * #texts, ValuePadding, 0, 0)
	for i, text in ipairs(texts) do
		local text2 = tostring(i)
		children[text2] = Roact.createElement(BorderedCellLabel, {
			text = tostring(text),
			size = udim,
			pos = udim_2 + UDim2.fromScale(ValueCellWidth * (i - 1), 0),
		})
	end
	return children
end

function LuauHeapViewEntry:render()
	if FFlagLuauHeapProfilerFoundationUI then
		local props = self.props
		local data = props.data
		local compare = props.compare
		local tokens = props.tokens

		local name
		if data.Name and data.Name ~= "" then
			name = data.Name
		else
			name = props.depth == 0 and "<root>" or "<anonymous>"
		end

		local v = if data.Source and data.Source ~= "" then data.Source else name

		local isExpandable = #data.Children > 0
			or compare ~= nil and #compare.Children > 0
			or props.customButtonPress ~= nil

		return Roact.createElement(Foundation.View, {
			tag = "col size-full-0 auto-y",
			Size = props.size,
			LayoutOrder = props.layoutOrder,
		}, {
			Row = Roact.createElement(FoundationHeapRow, {
				tokens = tokens,
				name = name,
				values = {
					formatHeapComparisonValue(data.TotalSize, if compare then compare.TotalSize else nil, tokens),
					formatHeapComparisonValue(data.Size, if compare then compare.Size else nil, tokens),
				},
				depth = props.depth,
				reserveChevron = true,
				isExpandable = isExpandable,
				isExpanded = self.state.expanded,
				onActivated = if isExpandable then props.customButtonPress or self.onButtonPress else nil,
				layoutOrder = -1,
				tooltipText = if v ~= name or self.state.nameTruncated then v else nil,
				nameSize = self.state.nameSize,
				onNameSizeChanged = self.onNameSizeChanged,
				nameRef = self.onNameRefChanged,
			}),
			Children = Roact.createFragment(
				self:renderChildren(data.Children, if compare then compare.Children else nil)
			),
		})
	end

	local props = self.props

	local size = props.size or UDim2.new(1, 0, 0, GraphEntryFrameHeight)
	local depth = props.depth
	local layoutOrder = props.layoutOrder or 0
	local inset = depth * DepthIndent

	local data = props.data
	local compare = props.compare

	local text
	if compare and compare.TotalSize ~= data.TotalSize then
		text = string.format(
			'%d <font color="#%s">(%s%d)</font>',
			data.TotalSize,
			compare.TotalSize > data.TotalSize and "0f0" or "f00",
			compare.TotalSize > data.TotalSize and "" or "+",
			data.TotalSize - compare.TotalSize
		)
	else
		text = string.format("%.0f", data.TotalSize)
	end

	local text2
	if compare and compare.Size ~= data.Size then
		text2 = string.format(
			'%d <font color="#%s">(%s%d)</font>',
			data.Size,
			compare.Size > data.Size and "0f0" or "f00",
			compare.Size > data.Size and "" or "+",
			data.Size - compare.Size
		)
	else
		text2 = string.format("%.0f", data.Size)
	end

	local texts = { text, text2 }

	local text3 = depth == 0 and "<root>" or "<anonymous>"
	local text4 = if not data.Name or #data.Name == 0 then text3 else data.Name
	local text5 = if not data.Source or #data.Source == 0 then text4 else data.Source

	local udim = UDim.new(1 - ValueCellWidth * #texts, -(CellPadding + inset))

	local isExpandable = #data.Children ~= 0
		or compare ~= nil and #compare.Children ~= 0
		or props.customButtonPress ~= nil
	local buttonPress = if props.customButtonPress then props.customButtonPress else self.onButtonPress

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		AutomaticSize = Enum.AutomaticSize.Y,
	}, {
		tooltip = if self.state.showTooltip
			then Roact.createElement(Tooltip, {
				text = text5,
				pos = self.state.tooltipPos,
			})
			else nil,

		layout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		button = Roact.createElement(BannerButton, {
			size = UDim2.new(1, 0, 0, GraphEntryFrameHeight),
			inset = inset,
			isExpanded = self.state.expanded,
			isExpandable = isExpandable,
			onButtonPress = buttonPress,
			onMouseEnter = self.onMouseEnter,
			onMouseLeave = self.onMouseLeave,
			onMouseMove = self.onMouseMove,
			layoutOrder = -1,
		}, {
			name = Roact.createElement(CellLabel, {
				text = text4,
				size = UDim2.new(udim, UDim.new(1, 0)),
				pos = UDim2.new(0, CellPadding + inset, 0, 0),
				textTruncate = Enum.TextTruncate.SplitWord,
				textWrapped = false,
			}),
			values = Roact.createFragment(self:renderValues(texts)),
		}),
		children = Roact.createFragment(self:renderChildren(data.Children, if compare then compare.Children else nil)),
	})
end

return LuauHeapViewEntry