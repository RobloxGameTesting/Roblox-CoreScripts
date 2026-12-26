local SponsoredTiles = script:FindFirstAncestor("SponsoredTiles")
local parent = SponsoredTiles.Parent

local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameCollectionItemTypes = DiscoveryTypes.GameCollectionItemTypes

local React = require(parent.React)
local GameTile = require(parent.GameTile)
local TwoByOneTile = require(SponsoredTiles.TwoByOneTile)
local getTileBadgeByPositionConfigFromEntry = GameTile.getTileBadgeByPositionConfigFromEntry
local resolveWideAssetId = GameTile.resolveWideAssetId
local VideoUtils = require(parent.VideoUtils)
local FFlagLuaAppEnableReportExperience = require(parent.SharedFlags).FFlagLuaAppEnableReportExperience
local FFlagLuaAppSponsoredTileFootnoteText = require(parent.SharedFlags).FFlagLuaAppSponsoredTileFootnoteText

local FFlagLuaAppEnableFlexibleFeatureTileVariants = require(parent.SharedFlags).FFlagLuaAppEnableFlexibleFeatureTileVariants

local function fn(props)
	local v = -((props.maxItemIndex or 0) + 1)
	local zIndex = if props.zIndex then props.zIndex + v else v

	local onSelectionGained = React.useCallback(function()
		if props.onSelectionGained then
			props.onSelectionGained(props.item, props.index, props.item.universeId)
		end
	end, { props.onSelectionGained, props.item, props.index })

	local tileBadge = getTileBadgeByPositionConfigFromEntry(props.item)

	return React.createElement(TwoByOneTile, {
		size = props.item.sizeOverride,
		layoutOrder = props.index,
		zIndex = zIndex,
		universeId = props.item.universeId,
		placeId = props.item.placeId,
		contentType = if FFlagLuaAppEnableFlexibleFeatureTileVariants then props.item.contentType else nil,
		clickoutUrl = if FFlagLuaAppEnableFlexibleFeatureTileVariants then props.item.clickoutUrl else nil,
		topicId = props.topicId,
		logoImageAssetId = props.item.logoAssetId,
		logoAspectRatio = props.item.logoAspectRatio,
		headline = props.item.headline,
		subtitle = props.item.subtitle,
		ctaText = props.item.ctaText,

		tileVariant = props.item.tileVariant,
		footnoteText = if FFlagLuaAppSponsoredTileFootnoteText then props.item.footnoteText else nil,
		badgeOverride = tileBadge,
		payerName = props.item.payerName,
		adId = props.item.adId,
		isSponsored = props.item.isSponsored,
		sponsoredUserCohort = props.sponsoredUserCohort,
		appPage = props.appPage,
		setGameHidden = props.setGameHidden,
		isHidden = props.isHidden,
		hoverKey = `TwoByOneTile_{props.impressionsTag or ""}_{props.index or "0"}_{props.item.universeId}`,
		impressionsTag = props.impressionsTag,
		index = props.index,
		reportGameDetailOpened = props.reportGameDetailOpened,
		reportExperienceLaunched = props.reportExperienceLaunched,
		enableSponsoredFeedback = props.enableSponsoredFeedback,
		enableReportAd = props.enableReportAd,
		enableReportExperience = if FFlagLuaAppEnableReportExperience then props.enableReportExperience else nil,
		enableExplicitFeedback = props.enableExplicitFeedback,
		placeIdOverride = props.item.placeIdOverride,
		launchDataOverride = props.item.launchDataOverride,
		onSelectionGained = onSelectionGained,
		onSelectionLost = props.onSelectionLost,

		wideAssetId = resolveWideAssetId(props.item.primaryWideImageAssetId, props.item, props.topicId),
		ageRatingLabel = props.item.ageRecommendationDisplayName,
		videoPlaybackContext = props.videoPlaybackContext,
		SelectionOrder = props.SelectionOrder,
	})
end

local memo = React.memo(fn)

local function renderTwoByOneTile(props)
	return React.createElement(memo, props), GameCollectionItemTypes.GameCollectionItemType.TwoByOneTile
end

return renderTwoByOneTile