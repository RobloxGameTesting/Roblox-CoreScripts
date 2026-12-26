local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local Components = script.Parent.Parent.Parent.Components
local DebugVisualizationsChart = require(Components.DebugVisualizations.DebugVisualizationsChart)
local UtilAndTab = require(Components.UtilAndTab)

local Actions = script.Parent.Parent.Parent.Actions
local DebugVisualizationsUpdateSearchFilter = require(Actions.DebugVisualizationsUpdateSearchFilter)

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainRowPadding = Constants.GeneralFormatting.MainRowPadding

local names = {
	"Performance",
	"Behavior",
	"Constraints",
	"Forces",
	"Networking",
	"Collision",
}

local MainViewDebugVisualizations = Roact.Component:extend("MainViewDebugVisualizations")

function MainViewDebugVisualizations:init()
	function self.onUtilTabHeightChanged(utilTabHeight)
		self:setState({ utilTabHeight = utilTabHeight })
	end

	function self.onCheckboxChanged(key, p)
		local dict = {}
		dict[key] = p
		self.props.dispatchDebugVisualizationsUpdateSearchFilter(nil, dict)
	end

	function self.onSearchTermChanged(p)
		self.props.dispatchDebugVisualizationsUpdateSearchFilter(p, {})
	end

	self.utilRef = Roact.createRef()

	self.state = { utilTabHeight = 0 }
end

function MainViewDebugVisualizations:didMount()
	local size = self.utilRef.current.Size
	self:setState({ utilTabHeight = size.Y.Offset })
end

function MainViewDebugVisualizations:didUpdate()
	local size = self.utilRef.current.Size
	if size.Y.Offset ~= self.state.utilTabHeight then
		self:setState({ utilTabHeight = size.Y.Offset })
	end
end

function MainViewDebugVisualizations:render()
	local size = self.props.size
	local formFactor = self.props.formFactor
	local tabList = self.props.tabList
	local debugVisualizationsSearchTerm = self.props.debugVisualizationsSearchTerm
	local debugVisualizationsTypeFilters = self.props.debugVisualizationsTypeFilters

	local utilTabHeight = self.state.utilTabHeight

	local orderedCheckboxState = {}
	for i, name in ipairs(names) do
		local state = debugVisualizationsTypeFilters[name]
		if state == nil then
			state = false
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
			searchTerm = debugVisualizationsSearchTerm,
			layoutOrder = 1,
			refForParent = self.utilRef,

			onHeightChanged = self.onUtilTabHeightChanged,
			onCheckboxChanged = self.onCheckboxChanged,
			onSearchTermChanged = self.onSearchTermChanged,
		}),

		DebugVisualizations = utilTabHeight > 0 and Roact.createElement(DebugVisualizationsChart, {
			size = UDim2.new(1, 0, 1, -utilTabHeight),
			searchTerm = debugVisualizationsSearchTerm,
			typeFilters = debugVisualizationsTypeFilters,
			layoutOrder = 2,
		}),
	})
end

local function mapStateToProps(props, _)
	return {
		debugVisualizationsSearchTerm = props.DebugVisualizationsData.debugVisualizationsSearchTerm,
		debugVisualizationsTypeFilters = props.DebugVisualizationsData.debugVisualizationsTypeFilters,
	}
end

local function mapDispatchToProps(callback)
	return {
		dispatchDebugVisualizationsUpdateSearchFilter = function(a, b)
			callback(DebugVisualizationsUpdateSearchFilter(a, b))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(MainViewDebugVisualizations)