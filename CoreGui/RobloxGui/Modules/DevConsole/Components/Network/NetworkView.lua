local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Constants = require(script.Parent.Parent.Parent.Constants)
local HeaderFrameHeight = Constants.NetworkFormatting.HeaderFrameHeight
local EntryFrameHeight = Constants.NetworkFormatting.EntryFrameHeight
local SummaryButtonHeight = Constants.NetworkFormatting.SummaryButtonHeight
local MinFrameWidth = Constants.NetworkFormatting.MinFrameWidth

local MainWindow = Constants.DefaultFontSize.MainWindow
local MainWindowHeader = Constants.Font.MainWindowHeader

local Components = script.Parent.Parent.Parent.Components
local BannerButton = require(Components.BannerButton)
local NetworkSummary = require(Components.Network.NetworkSummary)
local NetworkChart = require(Components.Network.NetworkChart)

local NetworkView = Roact.Component:extend("NetworkView")

function NetworkView:init(p)
	assert(p.targetNetworkData, "Make sure the NetworkData is assigned for this NetworkView")

	local currentData = p.targetNetworkData:getCurrentData()

	function self.onSortChanged(sortType)
		local sortType2 = p.targetNetworkData:getSortType()
		if sortType == sortType2 then
			self:setState({
				reverseSort = not self.state.reverseSort,
			})
		else
			p.targetNetworkData:setSortType(sortType)
			self:setState({ reverseSort = false })
		end
	end

	function self.onSummaryButton(_, _)
		self:setState({
			summaryExpanded = not self.state.summaryExpanded,
		})
	end

	function self.onDetailButton(_, _)
		self:setState({
			entriesExpanded = not self.state.entriesExpanded,
		})
	end

	self.ref = Roact.createRef()

	self.state = {
		httpSummaryTable = currentData.summaryTable,
		httpSummaryCount = currentData.summaryCount,
		httpEntryList = currentData.entryList,
		summaryExpanded = true,
		entriesExpanded = true,
		indexOfEntryExpanded = 0,
		reverseSort = false,
		absWidth = 0,
	}
end

function NetworkView:didUpdate()
	if self.ref.current and self.state.absWidth ~= self.ref.current.AbsoluteSize.X then
		self:setState({ absWidth = self.ref.current.AbsoluteSize.X })
	end
end

function NetworkView:didMount()
	local signal = self.props.targetNetworkData:Signal()
	self.httpEntryAddedConnector = signal:Connect(function(httpSummaryTable, httpSummaryCount, httpEntryList)
		self:setState({
			httpSummaryTable = httpSummaryTable,
			httpSummaryCount = httpSummaryCount,
			httpEntryList = httpEntryList,
		})
	end)

	if self.ref.current then
		self:setState({ absWidth = self.ref.current.AbsoluteSize.X })
	end
end

function NetworkView:willUnmount()
	self.httpEntryAddedConnector:Disconnect()
	self.httpEntryAddedConnector = nil
end

function NetworkView:render()
	local layoutOrder = self.props.layoutOrder
	local searchTerm = self.props.searchTerm
	local size = self.props.size

	local summaryExpanded = self.state.summaryExpanded
	local entriesExpanded = self.state.entriesExpanded
	local reverseSort = self.state.reverseSort
	local httpSummaryTable = self.state.httpSummaryTable
	local httpEntryList = self.state.httpEntryList
	local httpSummaryCount = self.state.httpSummaryCount

	local width = math.max(MinFrameWidth, self.state.absWidth)

	local v = SummaryButtonHeight * 2
	if summaryExpanded then
		v = v + httpSummaryCount * EntryFrameHeight + HeaderFrameHeight
	end

	local v2 = if self.ref.current then self.ref.current.AbsoluteSize.Y - v else size.Y.Offset - v

	local chartHeight = math.max(0, v2)

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundTransparency = 1,
		ClipsDescendants = true,

		LayoutOrder = layoutOrder,
		[Roact.Ref] = self.ref,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		SummaryButton = Roact.createElement(BannerButton, {
			size = UDim2.new(1, 0, 0, SummaryButtonHeight),
			pos = UDim2.new(),
			isExpanded = summaryExpanded,
			onButtonPress = self.onSummaryButton,
			layoutOrder = 1,
		}, {
			Text = Roact.createElement("TextLabel", {
				Text = "Summary",
				TextColor3 = Constants.Color.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextSize = MainWindow,
				Font = MainWindowHeader,
				Size = UDim2.new(1, -30, 0, SummaryButtonHeight),
				Position = UDim2.new(0, 30, 0, 0),
				BackgroundTransparency = 1,
			}),
		}),
		Summary = summaryExpanded and Roact.createElement(NetworkSummary, {
			width = width,
			httpSummaryTable = httpSummaryTable,
			layoutOrder = 2,
		}),
		DetailsButton = Roact.createElement(BannerButton, {
			size = UDim2.new(1, 0, 0, SummaryButtonHeight),
			pos = UDim2.new(),
			isExpanded = entriesExpanded,
			onButtonPress = self.onDetailButton,
			layoutOrder = 3,
		}, {
			Text = Roact.createElement("TextLabel", {
				Text = "Details",
				TextColor3 = Constants.Color.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextSize = MainWindow,
				Font = MainWindowHeader,
				Size = UDim2.new(1, -30, 0, SummaryButtonHeight),
				Position = UDim2.new(0, 30, 0, 0),
				BackgroundTransparency = 1,
			}),
		}),
		Entries = entriesExpanded and Roact.createElement(NetworkChart, {
			httpEntryList = httpEntryList,
			chartHeight = chartHeight,
			width = width,
			searchTerm = searchTerm,
			reverseSort = reverseSort,
			layoutOrder = 4,

			onSortChanged = self.onSortChanged,
		}),
	})
end

return NetworkView