local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local Components = script.Parent.Parent.Parent.Components
local ServerJobsChart = require(Components.ServerJobs.ServerJobsChart)
local UtilAndTab = require(Components.UtilAndTab)

local Actions = script.Parent.Parent.Parent.Actions
local ServerJobsUpdateSearchFilter = require(Actions.ServerJobsUpdateSearchFilter)

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainRowPadding = Constants.GeneralFormatting.MainRowPadding

local MainViewServerJobs = Roact.Component:extend("MainViewServerJobs")

function MainViewServerJobs:init()
	function self.onUtilTabHeightChanged(utilTabHeight)
		self:setState({ utilTabHeight = utilTabHeight })
	end

	function self.onSearchTermChanged(p)
		self.props.dispatchServerJobsUpdateSearchFilter(p, {})
	end

	self.utilRef = Roact.createRef()

	self.state = { utilTabHeight = 0 }
end

function MainViewServerJobs:didMount()
	local size = self.utilRef.current.Size
	self:setState({ utilTabHeight = size.Y.Offset })
end

function MainViewServerJobs:didUpdate()
	local size = self.utilRef.current.Size
	if size.Y.Offset ~= self.state.utilTabHeight then
		self:setState({ utilTabHeight = size.Y.Offset })
	end
end

function MainViewServerJobs:render()
	local size = self.props.size
	local formFactor = self.props.formFactor
	local tabList = self.props.tabList
	local jobsSearchTerm = self.props.jobsSearchTerm

	local utilTabHeight = self.state.utilTabHeight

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
			searchTerm = jobsSearchTerm,
			layoutOrder = 1,

			refForParent = self.utilRef,

			onHeightChanged = self.onUtilTabHeightChanged,
			onSearchTermChanged = self.onSearchTermChanged,
		}),

		ServerJobs = utilTabHeight > 0 and Roact.createElement(ServerJobsChart, {
			size = UDim2.new(1, 0, 1, -utilTabHeight),
			searchTerm = jobsSearchTerm,
			layoutOrder = 2,
		}),
	})
end

local function mapStateToProps(props, _)
	return { jobsSearchTerm = props.ServerJobsData.jobsSearchTerm }
end

local function mapDispatchToProps(callback)
	return {
		dispatchServerJobsUpdateSearchFilter = function(a, b)
			callback(ServerJobsUpdateSearchFilter(a, b))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(MainViewServerJobs)