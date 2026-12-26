local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local Components = script.Parent.Parent.Parent.Components
local ServerScripts = require(Components.Scripts.ServerScripts)
local UtilAndTab = require(Components.UtilAndTab)

local Actions = script.Parent.Parent.Parent.Actions
local ServerScriptsUpdateSearchFilter = require(Actions.ServerScriptsUpdateSearchFilter)

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainRowPadding = Constants.GeneralFormatting.MainRowPadding

local names = {
	"Active",
	"Inactive",
}

local MainViewScripts = Roact.PureComponent:extend("MainViewScripts")

function MainViewScripts:init()
	function self.onUtilTabHeightChanged(utilTabHeight)
		self:setState({ utilTabHeight = utilTabHeight })
	end

	function self.onCheckboxChanged(key, p)
		local v = { [key] = p }
		self.props.dispatchServerScriptsUpdateSearchFilter(nil, v)
	end

	function self.onSearchTermChanged(p)
		self.props.dispatchServerScriptsUpdateSearchFilter(p, {})
	end

	self.utilRef = Roact.createRef()

	self.state = { utilTabHeight = 0, isClientView = true }
end

function MainViewScripts:didMount()
	local size = self.utilRef.current.Size
	self:setState({ utilTabHeight = size.Y.Offset })
end

function MainViewScripts:didUpdate()
	local size = self.utilRef.current.Size
	if size.Y.Offset ~= self.state.utilTabHeight then
		self:setState({ utilTabHeight = size.Y.Offset })
	end
end

function MainViewScripts:render()
	local size = self.props.size
	local formFactor = self.props.formFactor
	local tabList = self.props.tabList
	local serverTypeFilters = self.props.serverTypeFilters

	local utilTabHeight = self.state.utilTabHeight

	local serverSearchTerm = self.props.serverSearchTerm

	local orderedCheckboxState = {}
	for i, name in ipairs(names) do
		local state = serverTypeFilters[name]
		if state == nil then
			state = true
		end
		orderedCheckboxState[i] = {
			name = name,
			state = state,
		}
	end

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundColor3 = Constants.Color.BaseGray,
		BackgroundTransparency = 1,
		LayoutOrder = 3,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			Padding = UDim.new(0, MainRowPadding),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		UtilAndTab = Roact.createElement(UtilAndTab, {
			windowWidth = size.X.Offset,
			formFactor = formFactor,
			tabList = tabList,
			orderedCheckboxState = orderedCheckboxState,
			searchTerm = serverSearchTerm,
			layoutOrder = 1,

			refForParent = self.utilRef,

			onHeightChanged = self.onUtilTabHeightChanged,
			onCheckboxChanged = self.onCheckboxChanged,
			onSearchTermChanged = self.onSearchTermChanged,
		}),

		ServerScripts = utilTabHeight > 0 and Roact.createElement(ServerScripts, {
			size = UDim2.new(1, 0, 1, -utilTabHeight),
			searchTerm = serverSearchTerm,
			scriptFilters = serverTypeFilters,
			layoutOrder = 2,
		}),
	})
end

local function mapStateToProps(props, _)
	return {
		serverSearchTerm = props.ScriptsData.serverSearchTerm,
		serverTypeFilters = props.ScriptsData.serverTypeFilters,
	}
end

local function mapDispatchToProps(callback)
	return {
		dispatchServerScriptsUpdateSearchFilter = function(a, b)
			callback(ServerScriptsUpdateSearchFilter(a, b))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(MainViewScripts)