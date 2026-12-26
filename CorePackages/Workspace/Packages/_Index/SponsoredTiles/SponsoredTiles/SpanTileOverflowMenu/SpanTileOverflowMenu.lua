local SponsoredTiles = script:FindFirstAncestor("SponsoredTiles")
local parent = SponsoredTiles.Parent

local React = require(parent.React)

local AppBlox = require(parent.AppBlox)
local useOverflowMenuOpen = AppBlox.useOverflowMenuOpen
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local gameTileOverflowMenuAction = DiscoveryAnalytics.Events.gameTileOverflowMenuAction

local GameTile = require(parent.GameTile)
local GameTileContextualActions = GameTile.GameTileContextualActions
local GameTileOverflowMenu = GameTile.GameTileOverflowMenu

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppGameTileNotInterestedDirectAction = SharedFlags.FFlagLuaAppGameTileNotInterestedDirectAction
local FFlagLuaAppEnableNxMRoduxApportioning = SharedFlags.FFlagLuaAppEnableNxMRoduxApportioning

local function SpanTileOverflowMenu(props)
	local hoverKey = props.hoverKey
	local overflowMenuOpen = useOverflowMenuOpen(hoverKey)

	local text = React.useMemo(function(): string
		local keys = {}
		for key, _ in props.availableMenuItems do
			table.insert(keys, key)
		end
		return table.concat(keys, ",")
	end, { props.availableMenuItems })

	local callback = React.useCallback(
		function(flag: boolean, availableMenuItems: string?)
			local v = {
				universeId =
					if FFlagLuaAppEnableNxMRoduxApportioning then tostring(props.universeId or "") else props.universeId,
				sortId = props.topicId,
				actionType = flag and "GameTileOverflowMenuClosed" or "GameTileOverflowMenuOpened",

				availableMenuItems = availableMenuItems,
				contentType = if FFlagLuaAppEnableNxMRoduxApportioning then props.contentType else nil,
			}

			gameTileOverflowMenuAction(v, props.appPage or "Unknown")
		end,
		{
			props.universeId,
			props.appPage,
			props.topicId,
			if FFlagLuaAppEnableNxMRoduxApportioning then props.contentType else nil,
		}
	)

	local ref = React.useRef(false)
	local onMenuOpenChanged = React.useCallback(
		function(flag: boolean, p: string?)
			ref.current = true
			callback(flag, p)
		end,
		{ callback }
	)

	local ref2 = React.useRef(overflowMenuOpen)
	React.useEffect(function()
		if overflowMenuOpen ~= ref2.current then
			ref2.current = overflowMenuOpen
			if overflowMenuOpen and not ref.current then
				callback(false, text)
			end
			ref.current = false
		end
	end, { overflowMenuOpen, text, callback })

	local hasKey = (props.isHovered or props.isSelected or overflowMenuOpen) and next(props.availableMenuItems) ~= nil
	if not hasKey then
		return nil
	end

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = props.zIndex,
	}, {
		OverflowMenu = React.createElement(
			if FFlagLuaAppGameTileNotInterestedDirectAction then GameTileContextualActions else GameTileOverflowMenu,
			{
				isHovered = props.isHovered,
				isSelected = props.isSelected,
				universeId = tostring(props.universeId or ""),
				placeId = props.placeId,
				collectionId = props.topicId,
				appPage = props.appPage,
				setGameHidden = props.setGameHidden,
				menuKey = hoverKey,
				menuOpen = overflowMenuOpen,
				onMenuOpenChanged = onMenuOpenChanged,
				parentRef = props.parentRef,
				isSponsored = props.isSponsored,
				payerName = props.payerName,
				sponsoredUserCohort = props.sponsoredUserCohort,
				adId = props.adId,
				availableMenuItems = props.availableMenuItems,
				contentType = if FFlagLuaAppEnableNxMRoduxApportioning then props.contentType else nil,
			}
		),
	})
end

return SpanTileOverflowMenu