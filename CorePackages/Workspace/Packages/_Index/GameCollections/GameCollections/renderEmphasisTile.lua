local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent

local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameCollectionItemTypes = DiscoveryTypes.GameCollectionItemTypes

local React = require(parent.React)
local GameTile = require(parent.GameTile)
local EmphasisGameTile = GameTile.EmphasisGameTile
local VideoUtils = require(parent.VideoUtils)

local function fn(props)
	return React.createElement(EmphasisGameTile, {
		size = props.item.sizeOverride,
		index = props.index,
		layoutOrder = props.index,
		SelectionOrder = props.SelectionOrder,
		isDisabled = props.isDisabled,
		onSelectionGained = props.onHoldableFocused,
		onSelectionLost = props.onHoldableUnfocused,
		entry = props.item,
		topicId = props.topicId,
		source = props.source,
		referralSource = props.referralSource,
		playerCountStyle = props.playerCountStyle,
		hideGameStats = props.hideGameStats,
		gameTileLayoutType = props.gameTileLayoutType,
		useHoverTile = props.hoverTileEnabled,
		isContained = props.isContained,
		reportGameDetailOpened = props.reportGameDetailOpened,
		reportExperienceLaunched = props.reportExperienceLaunched,
		launchExperienceEventContext = props.launchExperienceEventContext,
		onPeekViewClosed = props.onPeekViewClosed,
		navigateToGameDetails = props.navigateToGameDetails,
		impressionsTag = props.impressionsTag,
		textSizeOffset = props.textSizeOffset,
		showDescription = props.item.showDescription,
		zIndex = props.zIndex,
		videoPlaybackContext = props.videoPlaybackContext,
	})
end
local memo = React.memo(fn)

local function renderEmphasisTile(props)
	return React.createElement(memo, props), GameCollectionItemTypes.GameCollectionItemType.EmphasisTile
end

return renderEmphasisTile