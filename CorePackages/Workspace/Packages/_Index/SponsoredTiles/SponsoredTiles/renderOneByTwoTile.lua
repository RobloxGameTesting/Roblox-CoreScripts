local SponsoredTiles = script:FindFirstAncestor("SponsoredTiles")
local parent = SponsoredTiles.Parent

local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameCollectionItemTypes = DiscoveryTypes.GameCollectionItemTypes
local React = require(parent.React)
local GameTile = require(parent.GameTile)
local OneByTwoTile = require(SponsoredTiles.OneByTwoTile)
local getTileBadgeByPositionConfigFromEntry = GameTile.getTileBadgeByPositionConfigFromEntry
local VideoUtils = require(parent.VideoUtils)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppEnableReportExperience = SharedFlags.FFlagLuaAppEnableReportExperience
local FFlagLuaAppEnableOneByTwoTileFunnelTelemetry = SharedFlags.FFlagLuaAppEnableOneByTwoTileFunnelTelemetry
local FFlagLuaAppSponsoredTileFootnoteText = SharedFlags.FFlagLuaAppSponsoredTileFootnoteText

local function fn(props)
	local tileBadge = getTileBadgeByPositionConfigFromEntry(props.item)

	local v = -((props.maxItemIndex or 0) + 1)
	local zIndex = if props.zIndex then props.zIndex + v else v

	local hoverKey = `OneByTwoTile_{props.impressionsTag or ""}_{props.index or "0"}_{props.item.universeId or props.item.clickoutUrl}`

	local onSelectionGained = React.useCallback(function()
		if props.onSelectionGained then
			props.onSelectionGained(props.item, props.index, props.item.universeId)
		end
	end, { props.onSelectionGained, props.item, props.index })

	return React.createElement(OneByTwoTile, {
		size = props.item.sizeOverride,
		alignmentType = if props.item.spanOverride ~= nil then props.item.spanOverride.alignmentType else nil,
		zIndex = zIndex,
		hoverKey = hoverKey,
		contentType = props.item.contentType,
		universeId = props.item.universeId,
		placeId = props.item.placeId,
		placeIdOverride = props.item.placeIdOverride,
		launchDataOverride = props.item.launchDataOverride,
		referralSource = props.appPage,
		reportGameDetailOpened = props.reportGameDetailOpened,
		reportExperienceLaunched = props.reportExperienceLaunched,
		launchExperienceEventContext = props.launchExperienceEventContext,
		topicId = props.topicId,
		badgeOverride = tileBadge,
		primaryImageAssetId = props.item.primaryImageAssetId,
		primaryVideoAssetId = props.item.primaryVideoAssetId,
		attributionThumbnailAssetId = props.item.attributionThumbnailAssetId,
		logoImageAssetId = props.item.logoAssetId,
		logoAspectRatio = props.item.logoAspectRatio,
		headline = props.item.headline,
		subtitle = props.item.subtitle,
		ctaText = props.item.ctaText or "",
		footnoteText = if FFlagLuaAppSponsoredTileFootnoteText then props.item.footnoteText else nil,
		adId = props.item.adId,
		impressionsTag = props.impressionsTag,
		index = props.index,
		clickoutUrl = props.item.clickoutUrl,
		videoPlaybackContext = props.videoPlaybackContext,
		videoAnalytics = props.videoAnalytics,
		pageContext = props.appPage,
		payerName = props.item.payerName,
		appPage = props.appPage,
		sponsoredUserCohort = props.sponsoredUserCohort,
		setGameHidden = props.setGameHidden,
		enableSponsoredFeedback = props.enableSponsoredFeedback,
		enableReportAd = props.enableReportAd,
		enableReportExperience = if FFlagLuaAppEnableReportExperience then props.enableReportExperience else nil,
		enableExplicitFeedback = props.enableExplicitFeedback,
		onSelectionGained = onSelectionGained,
		onSelectionLost = props.onSelectionLost,
		SelectionOrder = props.SelectionOrder,
		oneByTwoTileFlowId = if FFlagLuaAppEnableOneByTwoTileFunnelTelemetry then props.item.oneByTwoTileFlowId else nil,

		recommendationsRequestId =
			if FFlagLuaAppEnableOneByTwoTileFunnelTelemetry then props.item.recommendationsRequestId else nil,

		isSdui = if FFlagLuaAppEnableOneByTwoTileFunnelTelemetry then false else nil,
	})
end

local memo = React.memo(fn)

local function renderOneByTwoTile(props)
	return React.createElement(memo, props), GameCollectionItemTypes.GameCollectionItemType.OneByTwoTile
end

return renderOneByTwoTile