local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local PlayerIconInfoStore = require(parent.PlayerIconInfoStore)
local playerIconInfoStore = PlayerIconInfoStore.PlayerIconInfoStore

local getPlayerBadgeIcon = require(Package.Common.getPlayerBadgeIcon)
local LayoutValuesContext = require(Package.Common.LayoutValuesContext)
local PlayerListIcon = require(Package.Common.PlayerListIcon)
local PlayerRelationshipStore = require(Package.Common.PlayerRelationshipStore)

local function PlayerBadge(props)
	local layoutValues = React.useContext(LayoutValuesContext)
	local tokens = useTokens()
	local signalState = SignalsReact.useSignalState(playerIconInfoStore.getPlayerIconInfoReactive(props.player.UserId))

	local signalState2 = SignalsReact.useSignalState(PlayerRelationshipStore.getPlayerRelationshipReactive(props.player.UserId))
	local playerBadgeIcon = getPlayerBadgeIcon(layoutValues, props.player, signalState, signalState2)

	return React.createElement(PlayerListIcon, {
		icon = playerBadgeIcon,
		size = tokens.Size.Size_400,
		layoutOrder = props.layoutOrder,
	})
end

return React.memo(PlayerBadge)