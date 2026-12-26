local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent

local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Responsive = require(parent.Responsive)

local GameTileDirectAction = require(GameTile.GameTileDirectAction)
local GameTileOverflowMenu = require(GameTile.GameTileOverflowMenu)
local TileOverflowMenuItems = require(GameTile.GameTileConstants).TileOverflowMenuItems

local IconName = Foundation.Enums.IconName
local useLastInput = Responsive.useLastInput

local function countAvailableActions(availableMenuItems) -- 1 equivalent call inferred from this helper
	local count = 0

	for _, tileOverflowMenuItem in TileOverflowMenuItems do
		if availableMenuItems[tileOverflowMenuItem] then
			count += 1
		end
	end

	return count
end

local function GameTileContextualActions(props)
	local lastInput = useLastInput()
	local count = countAvailableActions(props.availableMenuItems) -- inferred equivalent call

	if
		lastInput == Responsive.Input.Pointer
		and not props.menuOpen
		and count == 1
		and props.availableMenuItems[TileOverflowMenuItems.NotInterested]
	then
		return React.createElement(
			GameTileDirectAction,
			Cryo.Dictionary.join(props, {
				actionId = TileOverflowMenuItems.NotInterested,
				iconOverride = { name = IconName.X },
			})
		)
	end

	return React.createElement(GameTileOverflowMenu, props)
end

return GameTileContextualActions