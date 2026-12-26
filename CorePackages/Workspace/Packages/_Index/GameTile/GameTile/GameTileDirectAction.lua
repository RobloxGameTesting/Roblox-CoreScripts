local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent

local Cryo = require(parent.Cryo)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)

local GameTileOverflowMenu = require(GameTile.GameTileOverflowMenu)
local useGameTileActions = require(GameTile.useGameTileActions)

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconButton = Foundation.IconButton
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local gameTileOverflowMenuAction = DiscoveryAnalytics.Events.gameTileOverflowMenuAction

local FFlagLuaAppEnableNxMRoduxApportioning = SharedFlags.FFlagLuaAppEnableNxMRoduxApportioning
local FFlagLuaAppGameTileDirectActionTelemetry = SharedFlags.FFlagLuaAppGameTileDirectActionTelemetry

local function GameTileDirectAction(props)
	local tokens = useTokens()
	local availableMenuItems = React.useMemo(function()
		return { [props.actionId] = true }
	end, { props.actionId })
	local joined = Cryo.Dictionary.join(props, { availableMenuItems = availableMenuItems })

	local callback
	if FFlagLuaAppGameTileDirectActionTelemetry then
		callback = React.useCallback(
			function(p: string)
				gameTileOverflowMenuAction({
					universeId = props.universeId,
					sortId = props.collectionId or "",
					actionType = "GameTileOverflowMenuItemActivated",
					menuItem = p,
					availableMenuItems = p,
					contentType = if FFlagLuaAppEnableNxMRoduxApportioning then props.contentType else nil,
					isDirectAction = true,
				}, props.appPage)
			end,
			{
				props.appPage,
				props.universeId,
				props.collectionId,
				if FFlagLuaAppEnableNxMRoduxApportioning then props.contentType else nil,
			}
		)
	end

	local gameTileActions = useGameTileActions(
		joined,
		if FFlagLuaAppGameTileDirectActionTelemetry then callback else nil
	)
	local gameTileAction = gameTileActions[1]

	if not gameTileAction or not props.isHovered then
		return nil
	end
	local iconOverride = props.iconOverride or gameTileAction.icon
	local id = gameTileAction.id
	local onActivated = gameTileAction.onActivated
	if not iconOverride or not id or not onActivated then
		return nil
	end

	return React.createElement(View, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -tokens.Padding.Medium, 0, tokens.Padding.Medium),
		backgroundStyle = tokens.Color.OverMedia.OverMedia_0,
		tag = "auto-xy radius-circle",
	}, {
		IconButton = React.createElement(IconButton, {
			icon = iconOverride,
			isCircular = true,
			onActivated = function()
				onActivated(id)
			end,
			size = IconSize.Small,
			testId = "game-tile-direct-action",
			variant = ButtonVariant.Utility,
		}),
	})
end

return GameTileDirectAction