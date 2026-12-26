local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local PlayerListVisibilityStore = require(Package.Common.PlayerListVisibilityStore)
local PlayerContextualMenuStore = require(Package.Common.PlayerContextualMenuStore)

local Constants = require(Package.Common.Constants)

local stateLayer = { affordance = StateLayerAffordance.None }

local function LeaderboardScrimMobile()
	local tokens = useTokens()
	local visible = SignalsReact.useSignalBinding(PlayerListVisibilityStore.getEffectiveVisible)

	local onActivated = React.useCallback(function()
		PlayerContextualMenuStore.closeContextMenu()
		PlayerListVisibilityStore.setVisible(false)
	end, {})

	return React.createElement(View, {
		tag = "size-full",
		ZIndex = 0,
		backgroundStyle = tokens.Color.Common.Scrim,
		Visible = visible,
		onActivated = onActivated,
		stateLayer = stateLayer,
		selection = Constants.NOT_SELECTABLE,
	})
end

local function LeaderboardScrim(props)
	if not props.isSmallTouchDevice then
		return nil
	end
	return React.createElement(LeaderboardScrimMobile)
end

return React.memo(LeaderboardScrim)