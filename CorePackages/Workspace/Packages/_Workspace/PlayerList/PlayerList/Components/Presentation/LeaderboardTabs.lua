local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local RobloxTranslator = require(parent.RobloxTranslator)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local IXPServiceWrapper = require(parent.IXPServiceWrapper).IXPServiceWrapper

local View = Foundation.View
local Tabs = Foundation.Tabs
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize

local usePlatformLeaderboard = require(Package.Hooks.usePlatformLeaderboard)
local FallbackSignals = require(Package.Common.FallbackSignals)
local FFlagPlayerListLocalizeGameText = require(Package.Flags.FFlagPlayerListLocalizeGameText)
local PlayerListVisibilityStore = require(Package.Common.PlayerListVisibilityStore)

local FFlagPlatformLeaderboardsExposure3Enabled = require(Package.Flags.FFlagPlatformLeaderboardsExposure3Enabled)
local FStringPlatformLeaderboardsExposure3Layer = require(Package.Flags.FStringPlatformLeaderboardsExposure3Layer)

local function translateOrLegacy(p: string, p2: string) -- 3 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return RobloxTranslator:FormatByKey(p)
	end)
	if success and result and result ~= "" then
		return result
	end
	return p2
end

local list = {
	{ id = "server", text = translateOrLegacy("CoreScripts.TextChat.ChannelTabs.Here", "Here") }, -- inferred equivalent call
	{ id = "friends", text = translateOrLegacy("CommonUI.Features.Label.Friends", "Friends") }, -- inferred equivalent call
	{ id = "global", text = translateOrLegacy("CoreScripts.TextChat.ChannelTabs.Global2", "Global") }, -- inferred equivalent call
}

local function LeaderboardTabs(props)
	local platformLeaderboard = usePlatformLeaderboard()

	local getHasActiveLeaderboard
	if platformLeaderboard ~= nil then
		getHasActiveLeaderboard = platformLeaderboard.getHasActiveLeaderboard
	else
		getHasActiveLeaderboard = FallbackSignals.getHasActiveLeaderboard
	end

	local signalState = SignalsReact.useSignalState(getHasActiveLeaderboard)

	if FFlagPlatformLeaderboardsExposure3Enabled then
		local signalState2 = SignalsReact.useSignalState(PlayerListVisibilityStore.getEffectiveVisible)
		local v = if props.isVisible ~= nil then props.isVisible else signalState2
		local ref = React.useRef(false)

		React.useEffect(function()
			if v and signalState and not ref.current then
				ref.current = true
				IXPServiceWrapper:LogFlagLinkedUserLayerExposure(FStringPlatformLeaderboardsExposure3Layer)
			end
		end, { signalState, v })
	end

	local tabs

	if FFlagPlayerListLocalizeGameText then
		local localization = useLocalization({
			here = "CoreScripts.InGameMenu.Controls.Playerlist.Here",
			friends = "CoreScripts.InGameMenu.Controls.Playerlist.Friends",
			global = "CoreScripts.InGameMenu.Controls.Playerlist.Global",
		})
		tabs = {
			{ id = "server", text = localization.here },
			{ id = "friends", text = localization.friends },
			{ id = "global", text = localization.global },
		}
	else
		tabs = list
	end

	React.useEffect(function()
		if not signalState and props.onPlatformTabsUnavailable then
			props.onPlatformTabsUnavailable()
		end
	end, { signalState, props.onPlatformTabsUnavailable })

	local onActivated = React.useCallback(function(p)
		props.onActivated(tostring(p))
	end, { props.onActivated })

	if not signalState then
		return nil
	end

	return React.createElement(View, {
		Name = "CoreUI_LeaderboardTabs",
		LayoutOrder = props.layoutOrder,
		tag = "col size-full-0 auto-y",
	}, {
		Tabs = React.createElement(Tabs, {
			activeTabId = props.activeTabId,
			size = InputSize.Small,
			fillBehavior = FillBehavior.Fill,
			onActivated = onActivated,
			tabs = tabs,
		}),
	})
end

return React.memo(LeaderboardTabs)