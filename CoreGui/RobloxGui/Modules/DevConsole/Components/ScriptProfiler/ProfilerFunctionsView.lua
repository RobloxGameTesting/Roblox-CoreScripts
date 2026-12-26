local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local ProfilerDataFormatV2 = require(script.Parent.ProfilerDataFormatV2)
local ProfilerUtil = require(script.Parent.ProfilerUtil)

local getDurations = ProfilerUtil.getDurations
local formatSessionLength = ProfilerUtil.formatSessionLength
local getPluginFlag = ProfilerUtil.getPluginFlag

local Components = script.Parent.Parent.Parent.Components
local HeaderButton = require(Components.HeaderButton)
local ProfilerFunctionViewEntry = require(script.Parent.ProfilerFunctionViewEntry)

local Constants = require(script.Parent.Parent.Parent.Constants)

local LineWidth = Constants.GeneralFormatting.LineWidth
local LineColor = Constants.GeneralFormatting.LineColor
local HeaderFrameHeight = Constants.GeneralFormatting.HeaderFrameHeight
local EntryFrameHeight = Constants.GeneralFormatting.EntryFrameHeight
local NoResultSearchStr = Constants.GeneralFormatting.NoResultSearchStr
local HeaderNames = Constants.ScriptProfilerFormatting.HeaderNames
local ValueCellWidth = Constants.ScriptProfilerFormatting.ValueCellWidth
local CellPadding = Constants.ScriptProfilerFormatting.CellPadding
local ValuePadding = Constants.ScriptProfilerFormatting.ValuePadding

local ProfilerFunctionsView = Roact.PureComponent:extend("ProfilerView")

function ProfilerFunctionsView:renderChildren()
	local data = self.props.data
	assert(data.Version == 2)

	local durations = getDurations(data, 0)
	local children = {}
	local searchFilter = self.props.searchFilter
	local showPlugins = self.props.showPlugins
	local showGC = self.props.showGC
	local gcFunctionOffsets = self.props.gcFunctionOffsets

	local average = 1

	if self.props.average > 0 and self.props.sessionLength then
		local v = self.props.sessionLength / 1000
		average = v / self.props.average
	end

	for functionId, v in ipairs(data.Functions) do
		if #searchFilter > 0 and not searchFilter[functionId] then
			continue
		end
		if not showPlugins and getPluginFlag(data, v) then
			continue
		end

		children[functionId] = Roact.createElement(ProfilerFunctionViewEntry, {
			layoutOrder = (durations - v.TotalDuration) * 1_000_000,
			data = data,
			functionId = functionId,
			nodeName = v.Name,
			average = average,
			gcOffset = if not showGC then gcFunctionOffsets[functionId] else nil,
			percentageRatio = if self.props.showAsPercentages then durations / 100 else nil,
		})
	end

	return children
end

function ProfilerFunctionsView:render()
	local layoutOrder = self.props.layoutOrder
	local size = self.props.size
	local children

	if self.props.profiling and not self.props.data then
		children = Roact.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			Text = "Press Stop to Finish Profiling",
			TextColor3 = Constants.Color.Text,
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
		})
	elseif not self.props.data then
		children = Roact.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			Text = "Start Profiling to View Data",
			TextColor3 = Constants.Color.Text,
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
		})
	end

	local text = formatSessionLength(self.props.sessionLength)

	if text then
		text = "Session Duration: " .. text
	end

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
	}, {
		SessionInfo = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, HeaderFrameHeight),
			BackgroundTransparency = 1,
		}, {
			Name = Roact.createElement(HeaderButton, {
				text = text or "Session Info",
				size = UDim2.new(1 - ValueCellWidth * 2, -ValuePadding - CellPadding, 0, HeaderFrameHeight),
				pos = UDim2.new(0, CellPadding, 0, 0),
			}),

			TopHorizontal = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = LineColor,
				BorderSizePixel = 0,
			}),
		}),

		Header = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, HeaderFrameHeight),
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 0, 0, HeaderFrameHeight),
		}, {
			Name = Roact.createElement(HeaderButton, {
				text = HeaderNames[1],
				size = UDim2.new(1 - ValueCellWidth * 2, -ValuePadding - CellPadding, 0, HeaderFrameHeight),
				pos = UDim2.new(0, CellPadding, 0, 0),
				sortfunction = self.onSortChanged,
			}),
			Inclusive = Roact.createElement(HeaderButton, {
				text = HeaderNames[2],
				size = UDim2.new(ValueCellWidth, -CellPadding, 0, HeaderFrameHeight),
				pos = UDim2.new(1 - ValueCellWidth * 1, ValuePadding, 0, 0),
				sortfunction = self.onSortChanged,
			}),
			TopHorizontal = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = LineColor,
				BorderSizePixel = 0,
			}),
			LowerHorizontal = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, LineWidth),
				Position = UDim2.new(0, 0, 1, 0),
				BackgroundColor3 = LineColor,
				BorderSizePixel = 0,
			}),
			Vertical1 = Roact.createElement("Frame", {
				Size = UDim2.new(0, LineWidth, 1, 0),
				Position = UDim2.new(1 - ValueCellWidth, 0, 0, 0),
				BackgroundColor3 = LineColor,
				BorderSizePixel = 0,
			}),
		}),

		Entries = Roact.createElement("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, -HeaderFrameHeight * 2),
			Position = UDim2.new(0, 0, 0, HeaderFrameHeight * 2),
			BackgroundTransparency = 1,
			VerticalScrollBarInset = Enum.ScrollBarInset.None,
			ScrollBarThickness = 5,
			CanvasSize = UDim2.fromScale(0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
		}, {
			Layout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Children = children or Roact.createFragment(self:renderChildren()),
		}),
	})
end

return ProfilerFunctionsView