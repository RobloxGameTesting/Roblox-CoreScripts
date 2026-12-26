local HttpService = game:GetService("HttpService")

local TopicContentsRodux = script:FindFirstAncestor("TopicContentsRodux")
local parent = TopicContentsRodux.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)
local parseBooleanString = require(parent.DiscoveryUtils).parseBooleanString
local OmniRecommendationsContentType = DiscoveryTypes.OmniRecommendationsContentType
local Result = require(parent.Result)

local FFlagEnableTopSongsSort = require(parent.SharedFlags).FFlagEnableTopSongsSort
local FFlagLuaAppEnableNxMRoduxApportioning = require(parent.SharedFlags).FFlagLuaAppEnableNxMRoduxApportioning

local FFlagLuaAppEnableOneByTwoTileFunnelTelemetry = require(parent.SharedFlags).FFlagLuaAppEnableOneByTwoTileFunnelTelemetry
local FFlagLuaAppSponsoredGamePreviewVideo = require(parent.SharedFlags).FFlagLuaAppSponsoredGamePreviewVideo
local FFlagLuaAppSponsoredTileFootnoteText = require(parent.SharedFlags).FFlagLuaAppSponsoredTileFootnoteText

local v = if FFlagLuaAppEnableOneByTwoTileFunnelTelemetry then {} else nil

local TopicContentsEntryModel = {}

function TopicContentsEntryModel.new()
	return {}
end

function TopicContentsEntryModel.mock(contentId: string?)
	local v = {}
	v.contentType = OmniRecommendationsContentType.Game
	v.contentId = contentId or "149757"
	v.isSponsored = false
	v.isShowSponsoredLabel = v.isSponsored
	v.adId = nil
	v.payerName = nil
	v.logoAssetId = nil
	v.logoAspectRatio = nil
	v.headline = nil
	v.subtitle = nil
	v.ctaText = nil

	v.tileVariant = nil
	v.footnoteText = nil
	v.badgePosition = nil
	v.badgeAnalyticsId = nil
	v.badgeType = nil
	v.badgeText = nil
	v.badgeIcon = nil
	v.badgeComponentType = nil
	v.componentType = nil
	v.alignmentType = nil
	v.minRowPadding = nil
	v.placeIdOverride = nil
	v.launchDataOverride = nil
	v.analyticsData = nil
	v.primaryWideImageAssetId = nil
	v.primaryWideImageListId = nil
	v.primaryWideVideoAssetId = nil
	v.sponsoredGamePreviewVideoEligible = nil
	v.primaryImageAssetId = nil
	v.primaryVideoAssetId = nil
	v.attributionThumbnailAssetId = nil
	v.clickoutUrl = nil
	if FFlagLuaAppEnableOneByTwoTileFunnelTelemetry then
		v.oneByTwoTileFlowId = nil
		v.recommendationsRequestId = nil
	end
	return v
end

function TopicContentsEntryModel.fromGamesApiData(data)
	if type(data.universeId) ~= "number" and type(data.universeId) ~= "string" then
		return Result.error("TopicContentsEntryModel.fromGamesApiData expects universeId to be a number or a string")
	end

	local topicContentsEntryModel = TopicContentsEntryModel.new()
	topicContentsEntryModel.contentType = OmniRecommendationsContentType.Game
	topicContentsEntryModel.contentId = tostring(data.universeId)
	topicContentsEntryModel.isSponsored = data.isSponsored
	topicContentsEntryModel.isShowSponsoredLabel = nil

	if data.isShowSponsoredLabel == nil then
		topicContentsEntryModel.isShowSponsoredLabel = true
	else
		topicContentsEntryModel.isShowSponsoredLabel = data.isShowSponsoredLabel
	end
	topicContentsEntryModel.adId = data.nativeAdData

	if data.contentMetadata then
		local contentMetadata = data.contentMetadata
		topicContentsEntryModel.badgePosition = contentMetadata.badgePosition
		topicContentsEntryModel.badgeAnalyticsId = contentMetadata.badgeAnalyticsId
		topicContentsEntryModel.badgeType = contentMetadata.badgeType
		topicContentsEntryModel.badgeText = contentMetadata.badgeText
		topicContentsEntryModel.badgeIcon = contentMetadata.badgeIcon
		topicContentsEntryModel.badgeComponentType = contentMetadata.badgeComponentType
	end

	return Result.success(topicContentsEntryModel)
end

function TopicContentsEntryModel.fromOmniAutocompleteApi(p)
	if type(p.universeId) ~= "number" and type(p.universeId) ~= "string" then
		return Result.error(
			"TopicContentsEntryModel.fromOmniAutocomplete expects universeId to be a number or a string"
		)
	end

	local topicContentsEntryModel = TopicContentsEntryModel.new()
	topicContentsEntryModel.contentType = OmniRecommendationsContentType.Game
	topicContentsEntryModel.contentId = tostring(p.universeId)

	if p.contentMetadata then
		local contentMetadata = p.contentMetadata
		topicContentsEntryModel.badgePosition = contentMetadata.badgePosition
		topicContentsEntryModel.badgeAnalyticsId = contentMetadata.badgeAnalyticsId
		topicContentsEntryModel.badgeType = contentMetadata.badgeType
		topicContentsEntryModel.badgeText = contentMetadata.badgeText
		topicContentsEntryModel.badgeIcon = contentMetadata.badgeIcon
		topicContentsEntryModel.badgeComponentType = contentMetadata.badgeComponentType
	end

	return Result.success(topicContentsEntryModel)
end
function TopicContentsEntryModel.fromExploreApiData(data)
	if type(data.universeId) ~= "number" and type(data.universeId) ~= "string" then
		return Result.error("TopicContentsEntryModel.fromExploreApiData expects universeId to be a number or a string")
	end

	local topicContentsEntryModel = TopicContentsEntryModel.new()
	topicContentsEntryModel.contentType = OmniRecommendationsContentType.Game
	topicContentsEntryModel.contentId = tostring(data.universeId)
	topicContentsEntryModel.isSponsored = data.isSponsored
	topicContentsEntryModel.adId = data.nativeAdData
	topicContentsEntryModel.isShowSponsoredLabel = nil

	if data.contentMetadata then
		local contentMetadata = data.contentMetadata
		topicContentsEntryModel.badgePosition = contentMetadata.badgePosition
		topicContentsEntryModel.badgeAnalyticsId = contentMetadata.badgeAnalyticsId
		topicContentsEntryModel.badgeType = contentMetadata.badgeType
		topicContentsEntryModel.badgeText = contentMetadata.badgeText
		topicContentsEntryModel.badgeIcon = contentMetadata.badgeIcon
		topicContentsEntryModel.badgeComponentType = contentMetadata.badgeComponentType
	end

	return Result.success(topicContentsEntryModel)
end

if FFlagEnableTopSongsSort then
	function TopicContentsEntryModel.songFromExploreApiData(p)
		if type(p.assetId) ~= "number" and type(p.assetId) ~= "string" then
			return Result.error(
				"TopicContentsEntryModel.songFromExploreApiData expects assetId to be a number or a string"
			)
		end

		local topicContentsEntryModel = TopicContentsEntryModel.new()
		topicContentsEntryModel.contentType = OmniRecommendationsContentType.Song
		topicContentsEntryModel.contentId = tostring(p.assetId)
		topicContentsEntryModel.isSponsored = false
		return Result.success(topicContentsEntryModel)
	end
end

function TopicContentsEntryModel.fromOmniRecommendations(data, recommendationsRequestId: string?)
	local topicContentsEntryModel = TopicContentsEntryModel.new()
	topicContentsEntryModel.contentType = data.contentType
	topicContentsEntryModel.contentId = tostring(data.contentId)

	if data.contentMetadata then
		topicContentsEntryModel.adId = data.contentMetadata.EncryptedAdTrackingData or nil
		topicContentsEntryModel.isSponsored = topicContentsEntryModel.adId ~= nil and topicContentsEntryModel.adId ~= ""
		topicContentsEntryModel.isShowSponsoredLabel = nil
		topicContentsEntryModel.payerName = data.contentMetadata.PayerName or nil

		topicContentsEntryModel.logoAssetId = data.contentMetadata.LogoAssetId
		topicContentsEntryModel.logoAspectRatio = data.contentMetadata.LogoAspectRatio
		topicContentsEntryModel.headline = data.contentMetadata.Headline
		topicContentsEntryModel.subtitle = data.contentMetadata.Subtitle
		topicContentsEntryModel.ctaText = data.contentMetadata.CtaText

		topicContentsEntryModel.tileVariant = data.contentMetadata.TileVariant
		if FFlagLuaAppSponsoredTileFootnoteText then
			topicContentsEntryModel.footnoteText = data.contentMetadata.FootnoteText
		end
		topicContentsEntryModel.badgePosition = data.contentMetadata.badgePosition
		topicContentsEntryModel.badgeAnalyticsId = data.contentMetadata.badgeAnalyticsId
		topicContentsEntryModel.badgeType = data.contentMetadata.badgeType
		topicContentsEntryModel.badgeText = data.contentMetadata.badgeText
		topicContentsEntryModel.badgeIcon = data.contentMetadata.badgeIcon
		topicContentsEntryModel.badgeComponentType = data.contentMetadata.badgeComponentType
		topicContentsEntryModel.componentType = data.contentMetadata.ComponentType
		topicContentsEntryModel.alignmentType = data.contentMetadata.AlignmentType
		topicContentsEntryModel.minRowPadding = data.contentMetadata.MinRowPadding
		if data.contentMetadata.PlaceIdOverride then
			topicContentsEntryModel.placeIdOverride = tostring(data.contentMetadata.PlaceIdOverride)
		else
			topicContentsEntryModel.placeIdOverride = nil
		end

		topicContentsEntryModel.launchDataOverride = data.contentMetadata.LaunchDataOverride
		if data.contentMetadata.PrimaryWideImageAssetId and data.contentMetadata.PrimaryWideImageAssetId ~= "" then
			topicContentsEntryModel.primaryWideImageAssetId = data.contentMetadata.PrimaryWideImageAssetId
		else
			topicContentsEntryModel.primaryWideImageAssetId = nil
		end

		topicContentsEntryModel.primaryWideImageListId = data.contentMetadata.PrimaryWideImageListId
		topicContentsEntryModel.primaryWideVideoAssetId = data.contentMetadata.PrimaryWideVideoAssetId
		if FFlagLuaAppSponsoredGamePreviewVideo then
			local sponsoredGamePreviewVideoEligible = data.contentMetadata.SponsoredGamePreviewVideoEligible
			if sponsoredGamePreviewVideoEligible then
				topicContentsEntryModel.sponsoredGamePreviewVideoEligible = parseBooleanString(sponsoredGamePreviewVideoEligible) == true
			else
				topicContentsEntryModel.sponsoredGamePreviewVideoEligible = false
			end
		end

		if FFlagLuaAppEnableNxMRoduxApportioning then
			topicContentsEntryModel.primaryImageAssetId = data.contentMetadata.PrimaryImageAssetId
		else
			topicContentsEntryModel.primaryImageAssetId = nil
		end

		if FFlagLuaAppEnableNxMRoduxApportioning then
			topicContentsEntryModel.primaryVideoAssetId = data.contentMetadata.PrimaryVideoAssetId
		else
			topicContentsEntryModel.primaryVideoAssetId = nil
		end

		if FFlagLuaAppEnableNxMRoduxApportioning then
			topicContentsEntryModel.attributionThumbnailAssetId = data.contentMetadata.AttributionThumbnailAssetId
		else
			topicContentsEntryModel.attributionThumbnailAssetId = nil
		end

		if FFlagLuaAppEnableNxMRoduxApportioning then
			topicContentsEntryModel.clickoutUrl = data.contentMetadata.ClickoutUrl
		else
			topicContentsEntryModel.clickoutUrl = nil
		end
	else
		topicContentsEntryModel.adId = nil
		topicContentsEntryModel.isSponsored = false
		topicContentsEntryModel.isShowSponsoredLabel = nil
		topicContentsEntryModel.payerName = nil
		topicContentsEntryModel.placeIdOverride = nil
		topicContentsEntryModel.launchDataOverride = nil
	end

	topicContentsEntryModel.analyticsData = data.analyticsData
	if FFlagLuaAppEnableOneByTwoTileFunnelTelemetry then
		local contentMetadata = data.contentMetadata
		if contentMetadata and contentMetadata.ComponentType == "OneByTwoTile" then
			local text = string.format(
				"%s:%s:%s",
				recommendationsRequestId or "",
				tostring(data.contentId),
				contentMetadata.EncryptedAdTrackingData or ""
			)
			local oneByTwoTileFlowId = v[text]
			if oneByTwoTileFlowId == nil then
				oneByTwoTileFlowId = HttpService:GenerateGUID(false):lower()
				v[text] = oneByTwoTileFlowId
			end
			topicContentsEntryModel.oneByTwoTileFlowId = oneByTwoTileFlowId
			topicContentsEntryModel.recommendationsRequestId = recommendationsRequestId
		end
	end

	return Result.success(topicContentsEntryModel)
end

return TopicContentsEntryModel