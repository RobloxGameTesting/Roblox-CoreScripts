local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent
local dependencies = require(FriendsLanding.dependencies)

local Roact = dependencies.Roact
local Logger = dependencies.Logger
local RoactRodux = dependencies.RoactRodux
local RoactAppExperiment = dependencies.RoactAppExperiment
local FriendsLandingContext = require(FriendsLanding.FriendsLandingContext)
local FriendsLandingAnalytics = require(FriendsLanding.FriendsLandingAnalytics)
local Navigator = require(FriendsLanding.Navigator)

local EnumScreens = require(FriendsLanding.EnumScreens)
local filterStates = require(FriendsLanding.Friends.filterStates)
local memoize = dependencies.memoize
local SocialLibraries = dependencies.SocialLibraries
local bottomInsetBackground = dependencies.SocialCommon.Components.BottomInsetBackground
local compose = SocialLibraries.RoduxTools.compose
local mapStateToProps = require(script.mapStateToProps)
local mapDispatchToProps = require(script.mapDispatchToProps)
local getInitialFilter = require(script.getInitialFilter)
local getInitialSection = require(script.getInitialSection)
local withLocalization = dependencies.withLocalization

local getFStringSocialAddFriendsPageLayer = dependencies.getFStringSocialAddFriendsPageLayer

local FFlagFriendsPageAlwaysOpenPPV = require(parent.SharedFlags).FFlagFriendsPageAlwaysOpenPPV
local FFlagFriendsDeepLinkInitialFilter = require(parent.SharedFlags).FFlagFriendsDeepLinkInitialFilter
local FFlagFriendsDeepLinkScrollToCandidates = require(parent.SharedFlags).FFlagFriendsDeepLinkScrollToCandidates

local function fn() end

local FriendsLandingEntryPoint = Roact.PureComponent:extend("FriendsLandingEntryPoint")

FriendsLandingEntryPoint.defaultProps = {
	renderAndroidBackButtonNavigationHandler = nil,
	luaAppPages = {},
	isLuobu = false,
	logger = nil,
	debug_willUnmount = nil,
}

function FriendsLandingEntryPoint:init()
	if self.props.logger then
		Logger:setParent(self.props.logger)
	end

	self.state = {
		filter = filterStates.All,
		topBar = {
			[EnumScreens.FriendsLanding] = { shouldRenderCenter = false },
		},
	}

	if FFlagFriendsDeepLinkInitialFilter then
		self.state.filter = getInitialFilter(self.props.initialFilter)
	end

	if FFlagFriendsDeepLinkScrollToCandidates then
		self.state.initialSection = getInitialSection(self.props.initialSection, self.state.filter)
	end

	self.localization = { pageError = "CommonUI.Messages.Response.PageError" }

	function self.setFilterKeys(filter)
		assert(type(filter) == "string", "Expected value to be a string")
		if FFlagFriendsDeepLinkScrollToCandidates and filter ~= self.state.filter then
			self:setState({ filter = filter, initialSection = Roact.None })
			return
		end
		self:setState({ filter = filter })
	end

	function self.showErrorToast(toastTitle: string)
		self.props.navigation.navigate(EnumScreens.GenericToast, {
			toastProps = {
				toastContent = { toastTitle = toastTitle },
			},
		})
	end

	function self.refreshPage(p)
		return self.props.refreshPageData({
			localUserId = self.props.localUserId,
			inactiveFriendsNetworkRequestStatus = self.props.inactiveFriendsNetworkRequestStatus,
			onError = function()
				self.showErrorToast(p.errorMessage)
				Logger:info("Refreshing FriendsLanding data failed")
			end,
			onResolve = p.onResolve or fn,
		})
	end

	self.getAnalytics = memoize(function(p)
		return FriendsLandingAnalytics.Class.new({
			Diag = self.props.diagService,
			EventStream = self.props.eventIngestService,
		}, p, self.props.getLoadingTimeInfo)
	end)
end

function FriendsLandingEntryPoint:render()
	return withLocalization(self.localization)(function(_)
		return Roact.createElement(
			FriendsLandingAnalytics.Context.Provider,
			{
				value = self.getAnalytics(self.props.localUserId),
			},
			{
				Roact.createElement(FriendsLandingContext.Provider, {
					value = {
						navigateToLuaAppPages = self.props.navigateToLuaAppPages,
						filter = self.state.filter,
						setFilterKeys = self.setFilterKeys,
						screenSize = self.props.screenSize,
						friendRequestCount = self.props.friendRequestCount,
						totalFriendCount = self.props.totalFriendCount,
						wideMode = self.props.wideMode,
						playerSearchPage = self.props.luaAppPages.playerSearchPage,
						diagService = self.props.diagService,
						eventIngestService = self.props.eventIngestService,

						isLuobu = self.props.isLuobu,
						refreshPage = self.refreshPage,
						friendsRequestEventListener = self.props.friendsRequestEventListener,
						robloxEventReceiver = self.props.robloxEventReceiver,
						addFriendsPageSearchbarEnabled = self.props.addFriendsPageSearchbarEnabled,
						openProfilePeekView = self.props.openProfilePeekView,
						openPlayerContextualMenu =
							if FFlagFriendsPageAlwaysOpenPPV then nil else self.props.openPlayerContextualMenu,
						openAmpUpsell = self.props.openAmpUpsell,
						passedNavParams = self.props.passedNavParams,
						initialSection =
							if FFlagFriendsDeepLinkScrollToCandidates then self.state.initialSection else nil,
					},
				}, {
					navigation = Roact.createElement(Navigator, {
						navigation = self.props.navigation,
					}),
					BottomInsetBackground = Roact.createElement(bottomInsetBackground),
				}),
			}
		)
	end)
end

function FriendsLandingEntryPoint.didMount(_)
	Logger:info("FriendsLandingEntryPoint mounted")
end

function FriendsLandingEntryPoint.willUnmount(p)
	Logger:info("FriendsLandingEntryPoint unmounted")
	if p.props.debug_willUnmount then
		p.props.debug_willUnmount()
	end
end

FriendsLandingEntryPoint = compose(
	RoactRodux.connect(mapStateToProps, mapDispatchToProps),
	RoactAppExperiment.connectUserLayer({ getFStringSocialAddFriendsPageLayer() }, function(dict, _)
		local v = dict[getFStringSocialAddFriendsPageLayer()] or {}
		return { addFriendsPageSearchbarEnabled = v.show_add_friends_page_search_bar }
	end, false)
)(FriendsLandingEntryPoint)

return FriendsLandingEntryPoint