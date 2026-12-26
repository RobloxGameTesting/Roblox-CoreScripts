local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local PlayerListVisibilityStore = require(Package.Common.PlayerListVisibilityStore)
local LeaderboardTabs = require(Package.Components.Presentation.LeaderboardTabs)
local PlatformLeaderboardView = require(Package.Components.Presentation.PlatformLeaderboardView)

local function LeaderboardTabsBody(props)
	local getEffectiveVisible = props.getEffectiveVisible or PlayerListVisibilityStore.getEffectiveVisible

	local signalState = SignalsReact.useSignalState(getEffectiveVisible)
	local leaderboardBody

	if props.activeTabId == "server" or not signalState then
		leaderboardBody = props.serverBody
	else
		local tab = props.activeTabId == "friends" and "Friends" or "Global"
		leaderboardBody = React.createElement(PlatformLeaderboardView, {
			tab = tab,
			layoutOrder = props.bodyLayoutOrder or 4,
		})
	end

	return React.createElement(React.Fragment, nil, {
		LeaderboardTabs = React.createElement(LeaderboardTabs, {
			activeTabId = props.activeTabId,
			onActivated = props.onActivated,
			onPlatformTabsUnavailable = props.onPlatformTabsUnavailable,
			layoutOrder = props.tabsLayoutOrder or 3,
		}),
		LeaderboardBody = leaderboardBody,
	})
end

return React.memo(LeaderboardTabsBody)