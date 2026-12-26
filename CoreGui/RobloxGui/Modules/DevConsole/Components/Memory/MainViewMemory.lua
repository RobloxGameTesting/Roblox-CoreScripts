local CorePackages = game:GetService("CorePackages")
local Stats = game:GetService("Stats")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local Components = script.Parent.Parent.Parent.Components
local ClientMemory = require(Components.Memory.ClientMemory)
local ServerMemory = require(Components.Memory.ServerMemory)
local UtilAndTab = require(Components.UtilAndTab)
local DataConsumer = require(Components.DataConsumer)

local Actions = script.Parent.Parent.Parent.Actions
local ClientMemoryUpdateSearchFilter = require(Actions.ClientMemoryUpdateSearchFilter)
local ServerMemoryUpdateSearchFilter = require(Actions.ServerMemoryUpdateSearchFilter)

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainRowPadding = Constants.GeneralFormatting.MainRowPadding

local defineFastFlag = game:DefineFastFlag("DevConsoleMemoryTrackingAlert", false)

local LogButton = Roact.Component:extend("LogButton")
function LogButton:init()
	function self.onAction()
		local memoryData = self.props.isClientView and self.props.ClientMemoryData or self.props.ServerMemoryData
		local text = "\n"
		local function line(text2) -- 3 equivalent calls inferred from this helper
			text ..= text2 .. "\n"
		end

		line("Name                                       Min   Max") -- inferred equivalent call
		line("----------------------------------------   ---   ---") -- inferred equivalent call

		local function recurseMemoryTree(list, memory, count)
			line(string.format( -- inferred equivalent call
				"%s %s %s %3d   %3d",
				string.rep(" ", count),
				list,
				string.rep(" ", 40 - count - #list),
				memory.min,
				memory.max
			))

			if memory.children then
				for k, child in pairs(memory.children) do
					recurseMemoryTree(k, child, count + 2)
				end
			end
		end
		recurseMemoryTree("Memory", memoryData._memoryData.Memory, 0)
		print(text)
	end
end

function LogButton:render()
	return Roact.createElement("TextButton", {
		Text = "Log",
		Visible = true,
		BorderSizePixel = 1,
		BackgroundColor3 = Constants.Color.UnselectedGray,
		TextColor3 = Constants.Color.Text,
		[Roact.Event.Activated] = self.onAction,
	})
end
LogButton = DataConsumer(LogButton, "ClientMemoryData", "ServerMemoryData")

local MainViewMemory = Roact.Component:extend("MainViewMemory")
function MainViewMemory:init()
	function self.onUtilTabHeightChanged(utilTabHeight)
		self:setState({ utilTabHeight = utilTabHeight })
	end

	function self.onClientButton()
		self:setState({ isClientView = true })
	end

	function self.onServerButton()
		self:setState({ isClientView = false })
	end

	function self.onSearchTermChanged(p)
		if self.state.isClientView then
			self.props.dispatchClientMemoryUpdateSearchFilter(p, {})
		else
			self.props.dispatchServerMemoryUpdateSearchFilter(p, {})
		end
	end

	self.utilRef = Roact.createRef()

	self.state = { utilTabHeight = 0, isClientView = true }
end

function MainViewMemory:didMount()
	local size = self.utilRef.current.Size
	self:setState({ utilTabHeight = size.Y.Offset })
end

function MainViewMemory:didUpdate()
	local size = self.utilRef.current.Size
	local offset = size.Y.Offset

	if offset ~= self.state.utilTabHeight then
		self:setState({ utilTabHeight = offset })
	end
end

local function shouldDisplayMemoryWarning(): boolean -- 1 equivalent call inferred from this helper
	return not Stats.MemoryTrackingEnabled
end

function MainViewMemory:render()
	local children = ({})
	local size = self.props.size
	local isDeveloperView = self.props.isDeveloperView
	local formFactor = self.props.formFactor
	local tabList = self.props.tabList

	local utilTabHeight = self.state.utilTabHeight
	local isClientView = self.state.isClientView
	local searchTerm = isClientView and self.props.clientSearchTerm or self.props.serverSearchTerm
	local result = false

	if defineFastFlag then
		result = shouldDisplayMemoryWarning() -- inferred equivalent call
	end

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
		onClientButton = isDeveloperView and self.onClientButton,
		onServerButton = isDeveloperView and self.onServerButton,
		onSearchTermChanged = self.onSearchTermChanged,
	}, {
		LogButton and Roact.createElement(LogButton, { isClientView = isClientView }),
	})

	if result then
		children.MemoryHeader = Roact.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 0, 20),
			Position = UDim2.new(0, 0, 0, 0),
			Text = "Memory category counters are disabled. Restart the client with the MicroProfiler on to guarantee counters are enabled.",
			TextColor3 = Constants.Color.Text,
			BackgroundColor3 = Color3.new(1, 0, 0),
			LayoutOrder = 2,
		})
	end

	if utilTabHeight > 0 then
		if isClientView then
			children.ClientMemory = Roact.createElement(ClientMemory, {
				size = UDim2.new(1, 0, 1, -utilTabHeight),
				searchTerm = searchTerm,
				layoutOrder = 3,
			})
		else
			children.ServerMemory = Roact.createElement(ServerMemory, {
				size = UDim2.new(1, 0, 1, -utilTabHeight),
				searchTerm = searchTerm,
				layoutOrder = 3,
			})
		end
	end

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundColor3 = Constants.Color.BaseGray,
		BackgroundTransparency = 1,
		LayoutOrder = 4,
	}, children)
end

local function mapStateToProps(props, _)
	return {
		clientSearchTerm = props.MemoryData.clientSearchTerm,
		clientTypeFilters = props.MemoryData.clientTypeFilters,
		serverSearchTerm = props.MemoryData.serverSearchTerm,
		serverTypeFilters = props.MemoryData.serverTypeFilters,
	}
end

local function mapDispatchToProps(callback)
	return {
		dispatchClientMemoryUpdateSearchFilter = function(a, b)
			callback(ClientMemoryUpdateSearchFilter(a, b))
		end,

		dispatchServerMemoryUpdateSearchFilter = function(a, b)
			callback(ServerMemoryUpdateSearchFilter(a, b))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(MainViewMemory)