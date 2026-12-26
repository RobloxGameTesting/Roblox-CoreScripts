local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local ProfilerDataFormatV2 = require(script.Parent.ProfilerDataFormatV2)
local ProfilerUtil = require(script.Parent.ProfilerUtil)

local getDurations = ProfilerUtil.getDurations
local getNativeFlag = ProfilerUtil.getNativeFlag
local getPluginFlag = ProfilerUtil.getPluginFlag
local standardizeChildren = ProfilerUtil.standardizeChildren

local Components = script.Parent.Parent.Parent.Components
local CellLabel = require(Components.CellLabel)
local BannerButton = require(Components.BannerButton)
local Tooltip = require(Components.Tooltip)

local Actions = script.Parent.Parent.Parent.Actions
local SetScriptProfilerRoot = require(Actions.SetScriptProfilerRoot)

local Constants = require(script.Parent.Parent.Parent.Constants)
local LineWidth = Constants.GeneralFormatting.LineWidth
local LineColor = Constants.GeneralFormatting.LineColor

local EntryFrameHeight = Constants.GeneralFormatting.EntryFrameHeight
local DepthIndent = Constants.ScriptProfilerFormatting.DepthIndent
local ValueCellWidth = Constants.ScriptProfilerFormatting.ValueCellWidth
local CellPadding = Constants.ScriptProfilerFormatting.CellPadding
local ValuePadding = Constants.ScriptProfilerFormatting.ValuePadding

local ProfilerViewEntry = Roact.PureComponent:extend("ProfilerViewEntry")

local function mapDispatchToProps(callback)
	return {
		dispatchSetScriptProfilerRoot = function(nodeId, functionId, nodeName: string?)
			callback(SetScriptProfilerRoot(nodeId, functionId, nodeName))
		end,
	}
end

local result = RoactRodux.UNSTABLE_connect2(nil, mapDispatchToProps)(ProfilerViewEntry)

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

local function getNodeName(props) -- 2 equivalent calls inferred from this helper
	local depth = props.depth
	local data = props.data
	local functionId = props.functionId

	local _ = data.Functions[functionId]

	local text = depth == 0 and functionId == 0 and "<root>" or "<anonymous>"
	local nodeName = props.nodeName
	if not nodeName or #nodeName == 0 then return text end

	return nodeName
end

function ProfilerViewEntry:init()
	self.state = {
		expanded = self.props.depth == 0 or self.props.expandedNodes[self.props.nodeId],
		showTooltip = false,
		tooltipPos = UDim2.fromOffset(0, 0),
	}

	function self.onButtonPress()
		self.props.expandedNodes[self.props.nodeId] = not self.state.expanded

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

	function self.onMouse2Click()
		self.props.dispatchSetScriptProfilerRoot(self.props.nodeId, self.props.functionId, getNodeName(self.props)) -- inferred equivalent call
	end
end

function ProfilerViewEntry:renderChildren(nodeIds)
	local children = {}
	if self.state.expanded then
		local percentageRatio = self.props.percentageRatio
		local durations = getDurations(self.props.data, self.props.nodeId)
		local depth = self.props.depth + 1
		local average = self.props.average
		local searchTerm = self.props.searchTerm
		local searchFilter = self.props.searchFilter
		local showPlugins = self.props.showPlugins
		local showGC = self.props.showGC
		local gcNodeOffsets = self.props.gcNodeOffsets
		local expandedNodes = self.props.expandedNodes

		local data = self.props.data
		local gcFuncId = data.GCFuncId

		if nodeIds then
			for functionId, nodeId in pairs(nodeIds) do
				if #searchFilter > 0 and not searchFilter[nodeId] then
					continue
				end
				if not showGC and functionId == gcFuncId then
					continue
				end

				local _ = data.Nodes[nodeId]
				local entry = data.Functions[functionId]

				if not showPlugins and getPluginFlag(data, entry) then
					continue
				end

				local durations2 = getDurations(data, nodeId)
				children[functionId] = Roact.createElement(result, {
					layoutOrder = (durations - durations2) * 1_000_000,
					depth = depth,
					data = data,
					nodeId = nodeId,
					functionId = functionId,
					nodeName = entry.Name,
					average = average,
					percentageRatio = percentageRatio,
					searchTerm = searchTerm,
					searchFilter = searchFilter,
					showPlugins = showPlugins,
					showGC = showGC,
					gcNodeOffsets = gcNodeOffsets,
					expandedNodes = expandedNodes,
				})
			end
		elseif self.props.nodeId == 0 then
			assert(nodeIds == nil)

			for k, category in data.Categories do
				if #searchFilter > 0 and not searchFilter[category.NodeId] then
					continue
				end

				local _ = data.Nodes[category.NodeId]
				local durations2 = getDurations(data, category.NodeId)

				local pluginOffset = self.props.pluginOffsets[k]
				local pluginGCOffset = self.props.pluginGCOffsets[k]

				if not showPlugins then
					durations2 -= pluginOffset

					if showGC then
						durations2 -= pluginGCOffset
					end
				end

				children[k] = Roact.createElement(result, {
					layoutOrder = (durations - durations2) * 1_000_000,
					depth = depth,
					data = data,
					nodeId = category.NodeId,
					functionId = nil,
					nodeName = category.Name,
					average = average,
					percentageRatio = percentageRatio,
					searchTerm = searchTerm,
					searchFilter = searchFilter,
					showPlugins = showPlugins,
					pluginOffset = pluginOffset,
					pluginGCOffset = pluginGCOffset,
					showGC = showGC,
					gcNodeOffsets = gcNodeOffsets,
					expandedNodes = expandedNodes,
				})
			end
		end
	end
	return children
end

function ProfilerViewEntry:renderValues(texts)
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

function ProfilerViewEntry:render()
	local props = self.props

	local size = props.size or UDim2.new(1, 0, 0, EntryFrameHeight)
	local depth = props.depth
	local layoutOrder = props.layoutOrder or 0
	local inset = depth * DepthIndent
	local percentageRatio = props.percentageRatio
	local data = props.data
	local showPlugins = props.showPlugins
	local showGC = props.showGC

	local nodeId = props.nodeId
	local functionId = props.functionId
	local entry = data.Functions[functionId]
	local node = data.Nodes[nodeId]

	local durations, v = getDurations(data, nodeId)

	durations /= self.props.average
	v /= self.props.average

	local nodeIds = standardizeChildren(data, node)

	if not showPlugins then
		if nodeId == 0 then
			local pluginOffsets = self.props.pluginOffsets
			durations -= pluginOffsets.Total or 0

			if showGC then
				durations -= self.props.pluginGCOffsets.Total or 0
			end
		else
			durations -= self.props.pluginOffset or 0

			if showGC then
				durations -= self.props.pluginGCOffset or 0
			end
		end
	end

	if not showGC then
		local gcNodeOffsets = props.gcNodeOffsets

		if nodeId == 0 then
			durations -= gcNodeOffsets.Total or 0
		else
			durations -= gcNodeOffsets[nodeId] or 0
		end
	end

	local text, text2

	if percentageRatio then
		if percentageRatio == 0 then
			text = "N/A"
			text2 = "N/A"
		else
			text = string.format("%.3f%%", durations / percentageRatio)
			text2 = string.format("%.3f%%", v / percentageRatio)
		end
	else
		text = string.format("%.3f", durations * 1000)
		text2 = string.format("%.3f", v * 1000)
	end

	local texts = { text, text2 }
	local nodeName = getNodeName(props) -- inferred equivalent call
	local sourceLocationString = ProfilerUtil.getSourceLocationString(data, entry, nodeName)

	local nativeFlag = getNativeFlag(data, entry)
	local pluginFlag = getPluginFlag(data, entry)

	if pluginFlag then
		nodeName ..= " <plugin>"
	end

	if nativeFlag then
		nodeName ..= " <native>"
	end

	local udim = UDim.new(1 - ValueCellWidth * #texts, -inset)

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
			inset = inset,
			isExpanded = self.state.expanded,
			isExpandable = nodeIds and next(nodeIds) ~= nil or depth == 0,
			onButtonPress = self.onButtonPress,
			onMouseEnter = self.onMouseEnter,
			onMouseLeave = self.onMouseLeave,
			onMouseMove = self.onMouseMove,
			onMouse2Click = self.onMouse2Click,
			layoutOrder = -1,
		}, {
			name = Roact.createElement(CellLabel, {
				text = nodeName,
				size = UDim2.new(udim, UDim.new(1, 0)),
				pos = UDim2.new(0, CellPadding + inset, 0, 0),
			}),
			values = Roact.createFragment(self:renderValues(texts)),
		}),
		children = Roact.createFragment(self:renderChildren(nodeIds)),
	})
end

return result