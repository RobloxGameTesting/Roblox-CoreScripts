local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local Modules = CoreGui.RobloxGui.Modules

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local RoactAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy).RoactAppPolicy

local ShareGame = Modules.Settings.Pages.ShareGame
local Constants = require(ShareGame.Constants)

local AppFeaturePolicies = require(CorePackages.Workspace.Packages.UniversalAppPolicy).AppFeaturePolicies
local eventStream = require(CorePackages.Workspace.Packages.Analytics).AnalyticsReporters.EventStream

local LayoutProvider = require(ShareGame.Components.LayoutProvider)

local ShareGameContainer = require(ShareGame.Components.ShareGameContainer)

local App = Roact.PureComponent:extend("App")

local function wrapWithProviders(children)
	return Roact.createElement(LayoutProvider, nil, {
		PolicyProvider = Roact.createElement(RoactAppPolicy.Provider, {
			policy = { AppFeaturePolicies },
		}, children),
	})
end

function App:render()
	local analytics = self.props.analytics
	local pageTarget = self.props.pageTarget

	local shareGamePageFrame
	if self.props.isPageOpen then
		shareGamePageFrame = Roact.createElement(ShareGameContainer, {
			analytics = analytics,
			zIndex = Constants.SHARE_GAME_Z_INDEX,
		})
	end

	return wrapWithProviders({
		Roact.createElement(Roact.Portal, { target = pageTarget }, {
			ShareGamePageFrame = shareGamePageFrame,
		}),
	})
end

function App:didMount()
	self.eventStream = eventStream.new(RbxAnalyticsService)
end

function App:willUnmount()
	self.eventStream:releaseRBXEventStream()
end

local UNSTABLE_connect2 = RoactRodux.UNSTABLE_connect2(function(p, _)
	return { isPageOpen = p.Page.IsOpen }
end)

return UNSTABLE_connect2(App)