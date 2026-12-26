local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)
local Foundation = require(parent.Foundation)

local View = Foundation.View

local LeaderboardTabsBody = require(Package.Components.Presentation.LeaderboardTabsBody)
local usePlatformLeaderboard = require(Package.Hooks.usePlatformLeaderboard)
local FallbackSignals = require(Package.Common.FallbackSignals)
local FFlagPlayerListReskin = require(Package.Flags.FFlagPlayerListReskin)

local LeaderboardViewChangeTelemetry
local function getLeaderboardViewChangeTelemetry() -- 3 equivalent calls inferred from this helper
	if LeaderboardViewChangeTelemetry == nil then
		LeaderboardViewChangeTelemetry = require(Package.Common.LeaderboardViewChangeTelemetry)
	end
	return LeaderboardViewChangeTelemetry
end

local function TabbedLeaderboardBody(props)
	local activeTabId, setActiveTabId = React.useState("server")

	local onActivated = setActiveTabId
	if FFlagPlayerListReskin then
		local platformLeaderboard = usePlatformLeaderboard()
		local getHasActiveLeaderboard = if platformLeaderboard ~= nil
			then platformLeaderboard.getHasActiveLeaderboard
			else FallbackSignals.getHasActiveLeaderboard

		React.useEffect(function()
			return Signals.createEffect(function(p)
				local hasActiveLeaderboard = getHasActiveLeaderboard(p)
				getLeaderboardViewChangeTelemetry().setCurrentTab(if hasActiveLeaderboard then activeTabId else nil) -- inferred equivalent call
			end)
		end, { activeTabId, getHasActiveLeaderboard })

		React.useEffect(function()
			return function()
				getLeaderboardViewChangeTelemetry().clearCurrentTab() -- inferred equivalent call
			end
		end, {})

		onActivated = React.useCallback(function(p: string)
			if p ~= activeTabId then
				getLeaderboardViewChangeTelemetry().logSwitchTab(p) -- inferred equivalent call
			end
			setActiveTabId(p)
		end, { activeTabId })
	end

	local onPlatformTabsUnavailable = React.useCallback(function()
		setActiveTabId("server")
	end, {})

	local children = {
		Header = props.panelHeader,
		HeaderDivider = props.panelDivider,
		LeaderboardTabsBody = React.createElement(LeaderboardTabsBody, {
			activeTabId = activeTabId,
			onActivated = onActivated,
			onPlatformTabsUnavailable = onPlatformTabsUnavailable,
			serverBody = props.serverBody,
		}),
	}
	if props.children then
		children = Cryo.Dictionary.join(children, props.children)
	end
	return React.createElement(View, props.panelProps, children)
end

return React.memo(TabbedLeaderboardBody)