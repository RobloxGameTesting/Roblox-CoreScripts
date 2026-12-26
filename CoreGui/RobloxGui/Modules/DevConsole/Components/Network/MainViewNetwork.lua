local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local Components = script.Parent.Parent.Parent.Components
local ClientNetwork = require(Components.Network.ClientNetwork)
local ServerNetwork = require(Components.Network.ServerNetwork)
local UtilAndTab = require(Components.UtilAndTab)

local Actions = script.Parent.Parent.Parent.Actions
local ClientNetworkUpdateSearchFilter = require(Actions.ClientNetworkUpdateSearchFilter)
local ServerNetworkUpdateSearchFilter = require(Actions.ServerNetworkUpdateSearchFilter)
local SetActiveTab = require(Actions.SetActiveTab)

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainRowPadding = Constants.GeneralFormatting.MainRowPadding

local MainViewNetwork = Roact.Component:extend("MainViewNetwork")

function MainViewNetwork:init()
	function self.onUtilTabHeightChanged(utilTabHeight)
		self:setState({ utilTabHeight = utilTabHeight })
	end

	function self.onClientButton()
		self.props.dispatchSetActiveTab("Network", true)
	end

	function self.onServerButton()
		self.props.dispatchSetActiveTab("Network", false)
	end

	function self.onSearchTermChanged(p)
		if self.props.isClientView then
			self.props.dispatchClientNetworkUpdateSearchFilter(p, {})
		else
			self.props.dispatchServerNetworkUpdateSearchFilter(p, {})
		end
	end

	self.utilRef = Roact.createRef()

	self.state = { utilTabHeight = 0 }
end

function MainViewNetwork:didMount()
	local size = self.utilRef.current.Size
	self:setState({ utilTabHeight = size.Y.Offset })
end

function MainViewNetwork:didUpdate()
	local size = self.utilRef.current.Size
	if size.Y.Offset ~= self.state.utilTabHeight then
		self:setState({ utilTabHeight = size.Y.Offset })
	end
end

function MainViewNetwork:render()
	local children = ({})
	local size = self.props.size
	local formFactor = self.props.formFactor
	local tabList = self.props.tabList
	local isClientView = self.props.isClientView

	local utilTabHeight = self.state.utilTabHeight
	local searchTerm = isClientView and self.props.clientSearchTerm or self.props.serverSearchTerm

	children.UIListLayout = Roact.createElement("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, MainRowPadding),
	})

	children.UtilAndTab = Roact.createElement(UtilAndTab, {
		windowWidth = size.X.Offset,
		formFactor = formFactor,
		tabList = tabList,
		isClientView = isClientView,
		searchTerm = searchTerm,
		layoutOrder = 1,

		refForParent = self.utilRef,

		onHeightChanged = self.onUtilTabHeightChanged,
		onClientButton = self.onClientButton,
		onServerButton = self.onServerButton,
		onSearchTermChanged = self.onSearchTermChanged,
	})

	if utilTabHeight > 0 then
		if isClientView then
			children.ClientNetwork = Roact.createElement(ClientNetwork, {
				size = UDim2.new(1, 0, 1, -utilTabHeight),
				searchTerm = searchTerm,
				layoutOrder = 2,
			})
		else
			children.ServerNetwork = Roact.createElement(ServerNetwork, {
				size = UDim2.new(1, 0, 1, -utilTabHeight),
				searchTerm = searchTerm,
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
	return {
		isClientView = props.MainView.isClientView,
		clientSearchTerm = props.NetworkData.clientSearchTerm,
		serverSearchTerm = props.NetworkData.serverSearchTerm,
	}
end

local function mapDispatchToProps(callback)
	return {
		dispatchClientNetworkUpdateSearchFilter = function(a, b)
			callback(ClientNetworkUpdateSearchFilter(a, b))
		end,

		dispatchServerNetworkUpdateSearchFilter = function(a, b)
			callback(ServerNetworkUpdateSearchFilter(a, b))
		end,
		dispatchSetActiveTab = function(a, b)
			callback(SetActiveTab(a, b))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(MainViewNetwork)