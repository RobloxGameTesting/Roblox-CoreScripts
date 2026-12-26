local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent

local dependencies = require(FriendsLanding.dependencies)
local llama = dependencies.llama
local Roact = dependencies.Roact
local memoize = dependencies.memoize

local dictionary = llama.Dictionary

local FriendsLandingPage = require(FriendsLanding.Components.FriendsLandingPage)
local limitFriends = require(script.helpers.limitFriends)
local updateFriendsWithWidth = require(script.helpers.updateFriendsWithWidth)
local loadFriendGroup = require(script.helpers.loadFriendGroup)
local friendsPerRow = require(script.helpers.friendsPerRow)
local friendsPerLoadGroup = require(script.helpers.friendsPerLoadGroup)
local ShowMoreButton = require(FriendsLanding.Components.ShowMoreButton)
local ButtonClickEvents = require(FriendsLanding.FriendsLandingAnalytics.ButtonClickEvents)
local filterStates = require(FriendsLanding.Friends.filterStates)
local ShowMoreSectionTypeEnum = require(FriendsLanding.Enums.ShowMoreSectionTypeEnum)

local React = dependencies.React
local UIBlox = dependencies.UIBlox
local GridMetrics = UIBlox.App.Grid.GridMetrics
local useDesignTokens = require(parent.Style).useDesignTokens
local useUiModeInfo = require(parent.RobloxAppHooks).useUiModeInfo
local UiMode = require(parent.RobloxAppEnums).UiMode

local ShowMoreWrapper = Roact.PureComponent:extend("ShowMoreWrapper")

ShowMoreWrapper.defaultProps = {
	listComponent = FriendsLandingPage,
	itemSize = 175,
	visibleRows = 6,
	friends = {},
	analytics = nil,
	filter = filterStates.All,
	overrideRenderShowMore = nil,
	handleShowMore = nil,
	spacingIfEmpty = 48,
	sectionType = ShowMoreSectionTypeEnum.Friends,
}

function ShowMoreWrapper:init()
	self.state = {
		width = 100,
		filterFriendCounts = dictionary.map(filterStates, function()
			return self.props.visibleRows
		end),
		selectedItemIndex = nil,
	}

	function self.updateWidth(guiObject)
		self:setState(updateFriendsWithWidth(guiObject.AbsoluteSize.X))

		if self.props.onWidthUpdated then
			self.props.onWidthUpdated(guiObject.AbsoluteSize.X)
		end
	end

	function self.reset()
		self:setState(function(a, b)
			return {
				filterFriendCounts = dictionary.join(self.state.filterFriendCounts, {
					[self.props.filter] = friendsPerLoadGroup(a, b),
				}),
			}
		end)
	end

	function self.showMore()
		if self.props.analytics then
			self.props.analytics:buttonClick(ButtonClickEvents.LoadMoreUsers, {
				sectionType = self.props.sectionType,
			})
		end

		if self.props.fireOnShowMore then
			self.props.fireOnShowMore(self.props.sectionType)
		end

		if self.props.handleShowMore then
			self.props.handleShowMore(friendsPerRow(dictionary.join({ width = self.state.width }, self.props)))
			return
		end

		self:setState(function(p, p2)
			local filterFriendCounts = p.filterFriendCounts
			local filter = p2.filter
			local filterFriendCount = filterFriendCounts[filter]

			return dictionary.join(loadFriendGroup(p, p2), {
				selectedItemIndex = filterFriendCount + 1,
			})
		end)
	end

	self.limitFriends = memoize(limitFriends)

	self.renderShowMore = memoize(function(p, p2, callback)
		return function(layoutOrder)
			local v = callback and callback(p2)

			if p > p2 or v then
				return Roact.createElement(ShowMoreButton, {
					layoutOrder = layoutOrder,
					onSizeChange = self.updateWidth,
					onActivated = self.showMore,
				})
			end
			return Roact.createElement("Frame", {
				Name = "showMoreSpacing",
				Size = UDim2.fromOffset(0, self.props.spacingIfEmpty),
				BackgroundTransparency = 1,
				LayoutOrder = layoutOrder,
			})
		end
	end)

	function self.checkAndResetIfNeeded(p)
		if #self.props.friends ~= #p.friends or p.visibleRows ~= self.props.visibleRows then
			self.reset()
		end
	end
end

function ShowMoreWrapper:didUpdate(p)
	self.checkAndResetIfNeeded(p)
end

function ShowMoreWrapper:render()
	local filterFriendCounts = self.state.filterFriendCounts
	local filter = self.props.filter
	local filterFriendCount = filterFriendCounts[filter]
	return Roact.createElement(
		self.props.listComponent,
		dictionary.join(self.props, {
			friends = self.limitFriends(filterFriendCount, self.props.friends),
			showMore = self.showMore,
			totalFilteredFriends = #self.props.friends,
			renderShowMore = self.renderShowMore(
				#self.props.friends,
				filterFriendCount,
				self.props.overrideRenderShowMore
			),
			resetShowMore = self.reset,
			totalInactiveFriends = self.props.totalInactiveFriends,
			selectedItemIndex = self.state.selectedItemIndex,
		})
	)
end

local function ShowMoreWrapperFn(p)
	local designTokens = useDesignTokens()
	local uiModeInfo = useUiModeInfo()
	local isTenFoot = uiModeInfo.uiMode == UiMode.TenFoot

	local gridViewItemMetrics = designTokens.LuaApps.FriendsLanding.FriendsLandingPage.GridViewItemMetrics
	local gridHorizontalSpacing = designTokens.LuaApps.FriendsLanding.FriendsLandingPage.GridHorizontalSpacing
	local gridVerticalSpacing = designTokens.LuaApps.FriendsLanding.FriendsLandingPage.GridVerticalSpacing

	local customMetricsGetter = React.useMemo(function()
		if isTenFoot then
			return GridMetrics.makeCustomMetricsGetter(gridViewItemMetrics)
		end
		return nil
	end, { isTenFoot, gridViewItemMetrics })

	local state, setState = React.useState(100)

	local itemWidth = React.useMemo(function()
		if isTenFoot and customMetricsGetter and gridHorizontalSpacing then
			return customMetricsGetter(state, gridHorizontalSpacing).itemWidth
		end
		return nil
	end, { isTenFoot, customMetricsGetter, state, gridHorizontalSpacing })

	return React.createElement(
		ShowMoreWrapper,
		llama.Dictionary.join({
			onWidthUpdated = if isTenFoot then setState else nil,
			itemSize = itemWidth,
			getItemMetrics = customMetricsGetter,
			gridHorizontalSpacing = gridHorizontalSpacing,
			gridVerticalSpacing = gridVerticalSpacing,
		}, p)
	)
end

return ShowMoreWrapperFn