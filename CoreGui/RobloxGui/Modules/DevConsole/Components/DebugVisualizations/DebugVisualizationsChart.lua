local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local LinkingProtocol = require(CorePackages.Workspace.Packages.LinkingProtocol).LinkingProtocol

local Components = script.Parent.Parent.Parent.Components
local BannerButton = require(Components.BannerButton)
local BoxButton = require(Components.BoxButton)
local CellCheckbox = require(Components.CellCheckbox)
local CellLabel = require(Components.CellLabel)
local DataConsumer = require(Components.DataConsumer)
local DropDown = require(Components.DropDown)
local HeaderButton = require(Components.HeaderButton)

local Constants = require(script.Parent.Parent.Parent.Constants)
local GeneralFormatting = Constants.GeneralFormatting
local LineWidth = GeneralFormatting.LineWidth
local LineColor = GeneralFormatting.LineColor

local DebugVisualizationsFormatting = Constants.DebugVisualizationsFormatting
local ChartHeaderNames = DebugVisualizationsFormatting.ChartHeaderNames
local ChartCellWidths = DebugVisualizationsFormatting.ChartCellWidths
local HeaderFrameHeight = DebugVisualizationsFormatting.HeaderFrameHeight
local EntryFrameHeight = DebugVisualizationsFormatting.EntryFrameHeight
local CellPadding = DebugVisualizationsFormatting.CellPadding
local MinFrameWidth = DebugVisualizationsFormatting.MinFrameWidth
local LearnMoreWidth = DebugVisualizationsFormatting.LearnMoreWidth

local MainWindow = Constants.DefaultFontSize.MainWindow
local mainWindow = Constants.Font.MainWindow

local defineFastFlag = game:DefineFastFlag("SlimDevConsole2", false)
local TextService = defineFastFlag and game:GetService("TextService") or nil

local function getDescriptionWidth(xOffset, learnMoreUrl) -- 2 equivalent calls inferred from this helper
	if learnMoreUrl ~= nil then
		return xOffset - LearnMoreWidth - CellPadding * 2
	end
	return xOffset - CellPadding * 2
end

local function getDescriptionHeight(description, x): number -- 1 equivalent call inferred from this helper
	local textSize = TextService:GetTextSize(
		description,
		MainWindow,
		mainWindow,
		Vector2.new(x, math.huge)
	)
	return math.max(textSize.Y, EntryFrameHeight)
end

local sum = 0
for _, chartCellWidth in ipairs(ChartCellWidths) do
	sum += chartCellWidth
end

local udims = {}
local udims2 = {}
local udims3 = {}
local v = -sum / 2
table.insert(udims, UDim2.fromOffset(CellPadding, 0))
table.insert(udims2, UDim2.new(0.5, v - CellPadding, 0, HeaderFrameHeight))
table.insert(udims3, UDim2.new(0.5, v - CellPadding, 0, EntryFrameHeight))

for _, chartCellWidth in ipairs(ChartCellWidths) do
	table.insert(udims, UDim2.new(0.5, v + CellPadding, 0, 0))
	table.insert(udims2, UDim2.fromOffset(chartCellWidth - CellPadding, HeaderFrameHeight))
	table.insert(udims3, UDim2.fromOffset(chartCellWidth - CellPadding, EntryFrameHeight))
	v += chartCellWidth
end

table.insert(udims, UDim2.new(0.5, v + CellPadding, 0, 0))
table.insert(udims2, UDim2.new(0.5, -sum / 2 - CellPadding, 0, HeaderFrameHeight))
table.insert(udims3, UDim2.new(0.5, -sum / 2 - CellPadding, 0, EntryFrameHeight))

assert(
	#ChartCellWidths == 2,
	"DebugVisualizationsChart expected DebugVisualizationsFormatting CELL_WIDTHS to have a length of 2"
)

assert(
	#udims == 4,
	"DebugVisualizationsChart expected cellOffset to have length " .. 4
)

assert(
	#udims2 == 4,
	"DebugVisualizationsChart expected headerCellSize to have length " .. 4
)

assert(
	#udims3 == 4,
	"DebugVisualizationsChart expected entryCellSize to have length " .. 4
)

local udims4 = {}
for i, udim in ipairs(udims) do
	udims4[i] = UDim2.new(udim.X.Scale, udim.X.Offset - CellPadding, udim.Y.Scale, udim.Y.Offset)
end

local DebugVisualizationsChart = Roact.Component:extend("DebugVisualizationsChart")

local function constructHeader(sortfunction, xOffset)
	local children = ({})

	for i, text in ipairs(ChartHeaderNames) do
		children[text] = Roact.createElement(HeaderButton, {
			text = text,
			size = udims2[i],
			pos = udims[i],
			sortfunction = sortfunction,
		})
	end

	children.upperHorizontalLine = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, LineWidth),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundColor3 = LineColor,
		BorderSizePixel = 0,
	})

	children.lowerHorizontalLine = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, LineWidth),
		Position = UDim2.new(0, 0, 1, -LineWidth),
		BackgroundColor3 = LineColor,
		BorderSizePixel = 0,
	})

	for i = 2, #udims4 do
		local text = string.format("VerticalLine_%d", i)
		children[text] = Roact.createElement("Frame", {
			Size = UDim2.new(0, LineWidth, 1, 0),
			Position = udims4[i],
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		})
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(0, xOffset, 0, HeaderFrameHeight),
		BackgroundTransparency = 1,
	}, children)
end

local function constructEntry(
	props,
	xOffset,
	yOffset,
	yOffset2,
	layoutOrder,
	isExpanded,
	getOnButtonPress,
	getLearnMorePress
)
	local name = props.name
	local settingInfo = props.settingInfo

	local name2 = tostring(settingInfo.Name)

	local children = {}
	for i = 2, #udims4 do
		local text = string.format("line_%d", i)
		children[text] = Roact.createElement("Frame", {
			Size = UDim2.new(0, LineWidth, 1, 0),
			Position = udims4[i],
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		})
	end

	children[name] = Roact.createElement(CellLabel, {
		text = name2,
		size = udims3[1],
		pos = udims[1],
	})

	if defineFastFlag and settingInfo.Kind == "Dropdown" then
		local enumItems = settingInfo.EnumItems
		local selectedIndex = 1
		for i, enumItem in ipairs(enumItems) do
			if enumItem == settingInfo.Value then
				selectedIndex = i
				break
			end
		end
		children.checkbox = Roact.createElement("Frame", {
			Size = udims3[2],
			Position = udims[2],
			BackgroundTransparency = 1,
		}, {
			DropDown = Roact.createElement(DropDown, {
				buttonSize = UDim2.new(1, -CellPadding, 0, EntryFrameHeight - 8),
				position = UDim2.new(0, 0, 0, 4),
				dropDownList = settingInfo.DropDownList,
				selectedIndex = selectedIndex,
				onSelection = function(key)
					props.valueChangeCallback(name2, enumItems[key])
				end,
			}),
		})
	else
		children.checkbox = Roact.createElement(CellCheckbox, {
			name = name2,
			isSelected = settingInfo.Value,
			size = udims3[2],
			pos = udims[2],
			OnCheckboxClicked = props.valueChangeCallback,
		})
	end

	children.visualType = Roact.createElement(CellLabel, {
		text = settingInfo.Type,
		size = udims3[3],
		pos = udims[3],
	})

	children.tags = Roact.createElement(CellLabel, {
		text = tostring(settingInfo.Tagstring),
		size = udims3[4],
		pos = udims[4],
	})

	children.lowerHorizontalLine = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, LineWidth),
		Position = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = LineColor,
		BorderSizePixel = 0,
	})

	local learnMoreUrl
	local v, udim

	if defineFastFlag then
		learnMoreUrl = settingInfo.LearnMoreUrl

		v = learnMoreUrl ~= nil
		local descriptionWidth = getDescriptionWidth(xOffset, learnMoreUrl) -- inferred equivalent call
		udim = UDim2.new(0, descriptionWidth, 0, yOffset2)
	else
		v = true
		udim = UDim2.new(0, xOffset - LearnMoreWidth - CellPadding * 2, 0, EntryFrameHeight)
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(0, xOffset, 0, yOffset),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
	}, {
		Button = Roact.createElement(BannerButton, {
			size = UDim2.new(1, 0, 0, EntryFrameHeight),
			pos = UDim2.new(),
			isExpanded = isExpanded,
			onButtonPress = getOnButtonPress(name),
		}, children),

		DescriptionText = isExpanded and Roact.createElement(CellLabel, {
			pos = UDim2.new(0, CellPadding, 0, EntryFrameHeight + CellPadding),
			size = udim,
			text = tostring(settingInfo.Description),
		}),
		LearnMoreButton = isExpanded and v and Roact.createElement(BoxButton, {
			text = "Learn More",
			size = UDim2.new(0, LearnMoreWidth, 0, EntryFrameHeight),
			pos = UDim2.new(0, xOffset - LearnMoreWidth - CellPadding, 0, EntryFrameHeight + CellPadding),
			onClicked = if defineFastFlag then getLearnMorePress(name, learnMoreUrl) else getLearnMorePress(name),
		}),
	})
end

function populateEntries(
	searchTerm,
	typeFilters,
	visualizationEntries,
	reverseSort,
	canvasPos,
	absScrollSize,
	xOffset,
	expandedEntry,
	getOnButtonPress,
	getLearnMorePress
)
	local result = ({})

	result.UIListLayout = Roact.createElement("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	local tags = {}
	for tag, typeFilter in pairs(typeFilters) do
		if typeFilter then
			table.insert(tags, tag)
		end
	end

	local len = #visualizationEntries
	local sum = 0

	if absScrollSize and canvasPos then
		local yOffset = -1
		local sum2 = 0
		local count = 0

		for i, visualizationEntry in ipairs(visualizationEntries) do
			local v = false
			if searchTerm then
				local name = tostring(visualizationEntry.settingInfo.Name)
				v = string.find(name:lower(), searchTerm:lower()) ~= nil
					or string.find(visualizationEntry.name:lower(), searchTerm:lower()) ~= nil
			end
			if #tags > 0 then
				local found = false
				for _, tag in pairs(tags) do
					if table.find(visualizationEntry.settingInfo.Tags, tag) ~= nil then
						found = true
						break
					end
				end
				if searchTerm then
					v = v and found
				else
					searchTerm = true
					v = found
				end
			end

			if searchTerm and not v then
				continue
			end
			local isExpanded = expandedEntry == visualizationEntry.name
			local v2
			local v3 = EntryFrameHeight
			if defineFastFlag then
				if isExpanded then
					local learnMoreUrl = visualizationEntry.settingInfo.LearnMoreUrl
					local descriptionWidth = getDescriptionWidth(xOffset, learnMoreUrl) -- inferred equivalent call

					v3 = getDescriptionHeight(tostring(visualizationEntry.settingInfo.Description), descriptionWidth) -- inferred equivalent call

					v2 = EntryFrameHeight + v3 + CellPadding * 2
				else
					v2 = EntryFrameHeight
				end
			else
				v2 = isExpanded and EntryFrameHeight * 2 + CellPadding * 2 or EntryFrameHeight
			end

			if sum + EntryFrameHeight >= canvasPos.Y then
				if sum2 < absScrollSize.Y then
					local v4 = reverseSort and len - i or i
					result[i] = constructEntry(
						visualizationEntry,
						xOffset,
						v2,
						v3,
						v4 + 1,
						isExpanded,
						getOnButtonPress,
						getLearnMorePress
					)
				end
				if yOffset < 0 then
					yOffset = sum
				else
					sum2 += EntryFrameHeight
				end
				count += 1
			end

			sum += v2
		end

		if count == 0 then
			result.NoneFound = Roact.createElement("TextLabel", {
				Size = UDim2.fromScale(1, 1),
				Text = "No DebugVisualizations Found",
				TextColor3 = LineColor,
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			})
		else
			result.WindowingPadding = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, yOffset),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			})
		end
	end

	return result, sum
end

function DebugVisualizationsChart:init(p)
	local currentData = p.DebugVisualizationsData:getCurrentData()

	function self.getOnButtonPress(expandedEntry)
		return function(_, _)
			self:setState({
				expandedEntry = self.state.expandedEntry ~= expandedEntry and expandedEntry,
			})
		end
	end

	function self.getLearnMorePress(p, p2)
		return function(_, _)
			local default = LinkingProtocol.default

			local v
			if defineFastFlag then
				v = p2
			else
				v = "https://create.roblox.com/docs/reference/engine/classes/PhysicsSettings#" .. p
			end
			default:openURL(v)
		end
	end

	function self.onSortChanged(sortType)
		local sortType2 = p.DebugVisualizationsData:getSortType()
		if sortType == sortType2 then
			self:setState(function(p)
				return {
					reverseSort = not p.reverseSort,
				}
			end)
		else
			p.DebugVisualizationsData:setSortType(sortType)
			self:setState({ reverseSort = false })
		end
	end

	function self.onCanvasPosChanged()
		local canvasPosition = self.scrollingRef.current.CanvasPosition
		self:setState({ canvasPos = canvasPosition })
	end

	self.scrollingRef = Roact.createRef()

	self.state = {
		visualizationEntries = currentData,
		reverseSort = false,
		expandedEntry = nil,
	}
end

function DebugVisualizationsChart:didUpdate()
	if self.scrollingRef.current then
		local absoluteSize = self.scrollingRef.current.AbsoluteSize
		local absScrollSize = self.state.absScrollSize
		if absoluteSize ~= absScrollSize then
			self:setState({ absScrollSize = absoluteSize })
		end
	end
end

function DebugVisualizationsChart:didMount()
	self.visualizationsUpdated = self.props.DebugVisualizationsData:Signal():Connect(function(visualizationEntries)
		self:setState({ visualizationEntries = visualizationEntries })
	end)

	if self.scrollingRef.current then
		local canvasPosition = self.scrollingRef.current:GetPropertyChangedSignal("CanvasPosition")
		self.canvasPosConnector = canvasPosition:Connect(self.onCanvasPosChanged)

		self:setState({
			absScrollSize = self.scrollingRef.current.AbsoluteSize,
			canvasPos = self.scrollingRef.current.CanvasPosition,
		})
	end
end

function DebugVisualizationsChart:willUnmount()
	self.visualizationsUpdated:Disconnect()
	self.visualizationsUpdated = nil
	self.canvasPosConnector:Disconnect()
	self.canvasPosConnector = nil
end

function DebugVisualizationsChart:render()
	local absScrollSize = self.state.absScrollSize
	local xOffset = absScrollSize and math.max(absScrollSize.X, MinFrameWidth) or MinFrameWidth

	local children, yOffset = populateEntries(
		self.props.searchTerm,
		self.props.typeFilters,
		self.state.visualizationEntries,
		self.state.reverseSort,
		self.state.canvasPos,
		absScrollSize,
		xOffset,
		self.state.expandedEntry,
		self.getOnButtonPress,
		self.getLearnMorePress
	)

	local size = self.props.size
	local layoutOrder = self.props.layoutOrder

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = layoutOrder,
	}, {
		Header = constructHeader(self.onSortChanged, xOffset),
		MainChart = Roact.createElement("ScrollingFrame", {
			Position = UDim2.fromOffset(0, HeaderFrameHeight),
			Size = UDim2.new(1, 0, 1, -HeaderFrameHeight),
			CanvasSize = UDim2.fromOffset(xOffset, yOffset),
			ScrollBarThickness = 6,
			BackgroundColor3 = Constants.Color.BaseGray,
			BackgroundTransparency = 1,

			[Roact.Ref] = self.scrollingRef,
		}, children),
	})
end

return DataConsumer(DebugVisualizationsChart, "DebugVisualizationsData")