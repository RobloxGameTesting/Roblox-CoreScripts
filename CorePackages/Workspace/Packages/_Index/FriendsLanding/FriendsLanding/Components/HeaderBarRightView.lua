local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent

local dependencies = require(FriendsLanding.dependencies)
local SocialLibraries = dependencies.SocialLibraries
local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox
local FriendsLandingContext = require(FriendsLanding.FriendsLandingContext)
local EnumScreens = require(FriendsLanding.EnumScreens)
local FriendsLandingAnalytics = require(FriendsLanding.FriendsLandingAnalytics)
local AddFriendsIcon = require(FriendsLanding.Components.AddFriendsIcon)
local memoize = dependencies.memoize
local IconButton = UIBlox.App.Button.IconButton
local Images = UIBlox.App.ImageSet.Images
local ButtonClickEvents = require(FriendsLanding.FriendsLandingAnalytics.ButtonClickEvents)
local compose = SocialLibraries.RoduxTools.compose
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local Sources = SocialLuaAnalytics.Analytics.Enums.Sources

local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage

local FFlagConnectionManagementChips = require(parent.SharedFlags).FFlagConnectionManagementChips

local function fn(p)
	return Roact.createElement(IconButton, {
		size = UDim2.fromOffset(0, 0),
		icon = Images["icons/common/search"],
		layoutOrder = p.layoutOrder,
		onActivated = p.goToSearchFriendsPage,
	})
end

local config = {
	SHOW_ADDFRIENDS_ICON = {
		[EnumScreens.FriendsLanding] = true,
		[EnumScreens.SearchFriends] = true,
	},
	SHOW_SEARCHFRIENDS_ICON = {
		[EnumScreens.FriendsLanding] = true,
		[EnumScreens.SearchFriends] = true,
		[EnumScreens.AddFriends] = true,
	},
}

local HeaderBarRightView = Roact.PureComponent:extend("HeaderBarRightView")

HeaderBarRightView.defaultProps = {
	layoutOrder = 1,
	onActivated = nil,
}

function HeaderBarRightView:init()
	self.goToFriendRequestsPage = memoize(function(_, p)
		return function()
			local friends = p == 0 and ButtonClickEvents.AddFriendsNoFriends or ButtonClickEvents.AddFriends
			self.props.analytics:buttonClick(friends)
			self.props.analytics:navigate(EnumScreens.AddFriends)

			return self.props.navigation.navigate(AppPage.AddFriendsPage)
		end
	end)

	self.goToSearchFriendsPage = memoize(function()
		return function()
			self.props.navigation.navigate(AppPage.UserSearch, {
				shouldShowUserSearchLandingPage = true,
				entryPoint = Sources.FriendsLanding,
			})
		end
	end)
end

function HeaderBarRightView:render()
	local navigation = self.props.navigation
	local entry, entry2

	if self.props.addFriendsPageSearchbarEnabled then
		config.SHOW_ADDFRIENDS_ICON[EnumScreens.SearchFriends] = false
	end

	if navigation and navigation.state then
		local routeName = navigation.state.routeName
		entry = config.SHOW_SEARCHFRIENDS_ICON[routeName]
		entry2 = config.SHOW_ADDFRIENDS_ICON[routeName]
	end

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 72, 0, 36),
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		SearchFriendsIcon = entry and fn({
			goToSearchFriendsPage = self.goToSearchFriendsPage(),
			layoutOrder = 1,
		}),
		Padding = Roact.createElement("Frame", {
			Size = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
		}),
		AddFriendsIcon = entry2 and Roact.createElement(AddFriendsIcon, {
			onActivated = self.goToFriendRequestsPage(self.props.navigateToLuaAppPages, self.props.totalFriendCount),
			layoutOrder = 3,
			friendRequestCount = self.props.friendRequestCount,
			showTooltip = not FFlagConnectionManagementChips and self.props.totalFriendCount == 0,
		}),
	})
end

return compose(
	FriendsLandingAnalytics.connect(function(analytics)
		return { analytics = analytics }
	end),
	FriendsLandingContext.connect(function(data, _)
		return {
			navigateToLuaAppPages = data.navigateToLuaAppPages,
			friendRequestCount = data.friendRequestCount,
			totalFriendCount = data.totalFriendCount,
			luaAddFriendsPageEnabled = data.luaAddFriendsPageEnabled,
			addFriendsPageSearchbarEnabled = data.addFriendsPageSearchbarEnabled,
		}
	end)
)(HeaderBarRightView)