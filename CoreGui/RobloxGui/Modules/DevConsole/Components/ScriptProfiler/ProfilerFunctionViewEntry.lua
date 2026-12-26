local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local ProfilerUtil = require(script.Parent.ProfilerUtil)

local getDurations = ProfilerUtil.getDurations
local getSourceName = ProfilerUtil.getSourceName
local getLine = ProfilerUtil.getLine
local getNativeFlag = ProfilerUtil.getNativeFlag
local getPluginFlag = ProfilerUtil.getPluginFlag
local standardizeChildren = ProfilerUtil.standardizeChildren

local Components = script.Parent.Parent.Parent.Components
local CellLabel = require(Components.CellLabel)
local BannerButton = require(Components.BannerButton)
local Tooltip = require(Components.Tooltip)

local Constants = require(script.Parent.Parent.Parent.Constants)
local LineWidth = Constants.GeneralFormatting.LineWidth
local LineColor = Constants.GeneralFormatting.LineColor

local EntryFrameHeight = Constants.GeneralFormatting.EntryFrameHeight
local DepthIndent = Constants.ScriptProfilerFormatting.DepthIndent
local ValueCellWidth = Constants.ScriptProfilerFormatting.ValueCellWidth
local CellPadding = Constants.ScriptProfilerFormatting.CellPadding
local ValuePadding = Constants.ScriptProfilerFormatting.ValuePadding

local ProfilerFunctionViewEntry = Roact.PureComponent:extend("ProfilerFunctionViewEntry")

local function BorderedCellLabel(props)
	return Roact.createFragment({
		Label = Roact.createElement(CellLabel, {
			text = props.text,
			size = props.size,
			pos = props.pos,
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

function ProfilerFunctionViewEntry:init()
	self.state = {
		expanded = self.props.depth == 0,
		showTooltip = false,
		tooltipPos = UDim2.fromOffset(0, 0),
	}

	function self.onButtonPress()
		self:setState(function(_)
			return {
				expanded = not self.state.expanded,
			}
		end)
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

function ProfilerFunctionViewEntry:renderValues(texts)
	local children = {}
	local udim = UDim2.new(ValueCellWidth, -ValuePadding, 0, EntryFrameHeight)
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

function ProfilerFunctionViewEntry:render()
	local props = self.props

	local size = props.size or UDim2.new(1, 0, 0, EntryFrameHeight)
	local layoutOrder = props.layoutOrder or 0

	local percentageRatio = props.percentageRatio
	local data = props.data

	local functionId = props.functionId
	local entry = data.Functions[functionId]

	local v = entry.TotalDuration / self.props.average

	v -= self.props.gcOffset or 0

	local nativeFlag = getNativeFlag(data, entry)
	local pluginFlag = getPluginFlag(data, entry)

	local v2
	if percentageRatio then
		v2 = percentageRatio == 0 and "N/A" or string.format("%.3f%%", v / percentageRatio)
	else
		v2 = string.format("%.3f", v * 1000)
	end

	local list = { v2 }

	local text = props.nodeName
	if not text or #text == 0 then text = "<anonymous>" end

	local sourceLocationString = ProfilerUtil.getSourceLocationString(data, entry, text)

	if text == "<anonymous>" then
		text = sourceLocationString
		sourceLocationString = ""
	end

	if pluginFlag then
		text ..= " <plugin>"
	end

	if nativeFlag then
		text ..= " <native>"
	end

	local udim = UDim.new(1 - ValueCellWidth * #list, -0)

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		AutomaticSize = Enum.AutomaticSize.Y,
	}, {
		tooltip = if self.state.showTooltip
			then Roact.createElement(Tooltip, {
				text = sourceLocationString,
				pos = self.state.tooltipPos,
			})
			else nil,

		layout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		button = Roact.createElement(BannerButton, {
			size = UDim2.new(1, 0, 0, EntryFrameHeight),
			inset = 0,
			isExpanded = self.state.expanded,
			isExpandable = false,
			onButtonPress = self.onButtonPress,
			onMouseEnter = self.onMouseEnter,
			onMouseLeave = self.onMouseLeave,
			onMouseMove = self.onMouseMove,
			layoutOrder = -1,
		}, {
			name = Roact.createElement(CellLabel, {
				text = text,
				size = UDim2.new(udim, UDim.new(1, 0)),
				pos = UDim2.new(0, CellPadding + 0, 0, 0),
			}),
			values = Roact.createFragment(self:renderValues(list)),
		}),
	})
end

return ProfilerFunctionViewEntry