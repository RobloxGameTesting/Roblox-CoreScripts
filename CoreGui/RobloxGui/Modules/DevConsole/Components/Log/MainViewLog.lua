local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local Components = script.Parent.Parent.Parent.Components
local ClientLog = require(Components.Log.ClientLog)
local ServerLog = require(Components.Log.ServerLog)
local UtilAndTab = require(Components.UtilAndTab)
local DataConsumer = require(Components.DataConsumer)

local Actions = script.Parent.Parent.Parent.Actions
local SetActiveTab = require(Actions.SetActiveTab)

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainRowPadding = Constants.GeneralFormatting.MainRowPadding

local MsgTypeNamesOrdered = Constants.MsgTypeNamesOrdered

local MainViewLog = Roact.PureComponent:extend("MainViewLog")

function MainViewLog:init()
	function self.onUtilTabHeightChanged(utilTabHeight)
		self:setState({ utilTabHeight = utilTabHeight })
	end

	function self.onClientButton()
		self.props.dispatchSetActiveTab("Log", true)
	end

	function self.onServerButton()
		self.props.dispatchSetActiveTab("Log", false)
	end

	function self.onCheckboxChanged(a, b)
		if self.props.isClientView then
			self.props.ClientLogData:setFilter(a, b)
		else
			self.props.ServerLogData:setFilter(a, b)
		end
	end

	function self.filterUpdated()
		if self.forceUpdate then
			self:forceUpdate()
		else
			self:setState({})
		end
	end

	function self.onSearchTermChanged(searchTerm)
		if self.props.isClientView then
			self.props.ClientLogData:setSearchTerm(searchTerm)
		else
			self.props.ServerLogData:setSearchTerm(searchTerm)
		end
	end

	local filteredUpdatedSignal = self.props.ClientLogData:filterUpdatedSignal()
	self.clientFilterConnection = filteredUpdatedSignal:Connect(self.filterUpdated)

	local filteredUpdatedSignal2 = self.props.ServerLogData:filterUpdatedSignal()
	self.serverFilterConnection = filteredUpdatedSignal2:Connect(self.filterUpdated)

	self.utilRef = Roact.createRef()

	self.state = { utilTabHeight = 0 }
end

function MainViewLog:didMount()
	local size = self.utilRef.current.Size
	self:setState({ utilTabHeight = size.Y.Offset })
end

function MainViewLog:didUpdate()
	local size = self.utilRef.current.Size
	if size.Y.Offset ~= self.state.utilTabHeight then
		self:setState({ utilTabHeight = size.Y.Offset })
	end
end

function MainViewLog:willUnmount()
	if self.clientFilterConnection then
		self.clientFilterConnection:Disconnect()
		self.clientFilterConnection = nil
	end
	if self.serverFilterConnection then
		self.serverFilterConnection:Disconnect()
		self.serverFilterConnection = nil
	end
end

function MainViewLog:render()
	local size = self.props.size
	local formFactor = self.props.formFactor
	local isDeveloperView = self.props.isDeveloperView
	local tabList = self.props.tabList
	local isClientView = self.props.isClientView

	local utilTabHeight = self.state.utilTabHeight

	local searchTerm
	if isClientView then
		searchTerm = self.props.ClientLogData:getSearchTerm()
	else
		searchTerm = self.props.ServerLogData:getSearchTerm()
	end

	local children = ({})

	children.UIListLayout = Roact.createElement("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, MainRowPadding),
	})

	local filters
	if isClientView then
		filters = self.props.ClientLogData:getFilters()
	else
		filters = self.props.ServerLogData:getFilters()
	end

	local orderedCheckboxState = {}
	for i, name in ipairs(MsgTypeNamesOrdered) do
		orderedCheckboxState[i] = {
			name = name,
			state = filters[name],
		}
	end

	children.UtilAndTab = Roact.createElement(UtilAndTab, {
		windowWidth = size.X.Offset,
		formFactor = formFactor,
		tabList = tabList,
		orderedCheckboxState = orderedCheckboxState,
		isClientView = isClientView,
		searchTerm = searchTerm,
		layoutOrder = 1,

		refForParent = self.utilRef,

		onClientButton = isDeveloperView and self.onClientButton,
		onServerButton = isDeveloperView and self.onServerButton,
		onCheckboxChanged = self.onCheckboxChanged,
		onSearchTermChanged = self.onSearchTermChanged,
	})

	if utilTabHeight > 0 then
		if isClientView then
			children.ClientLog = Roact.createElement(ClientLog, {
				size = UDim2.new(1, 0, 1, -utilTabHeight),
				layoutOrder = 2,
			})
		else
			children.ServerLog = Roact.createElement(ServerLog, {
				size = UDim2.new(1, 0, 1, -utilTabHeight),
				layoutOrder = 2,
			})
		end
	end

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundColor3 = Constants.Color.BaseGray,
		BackgroundTransparency = 1,
		LayoutOrder = 3,
	}, children)
end

local function mapStateToProps(props, _)
	return { isClientView = props.MainView.isClientView }
end

local function mapDispatchToProps(callback)
	return {
		dispatchSetActiveTab = function(a, b)
			callback(SetActiveTab(a, b))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(
	DataConsumer(MainViewLog, "ClientLogData", "ServerLogData")
)