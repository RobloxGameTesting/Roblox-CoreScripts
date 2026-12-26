local TopicContentsRodux = script:FindFirstAncestor("TopicContentsRodux")
local TopicContentsEntryModel = require(TopicContentsRodux.TopicContentsEntryModel)

local parent = TopicContentsRodux.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)
local DiscoveryUtils = require(parent.DiscoveryUtils)
local OmniRecommendationsContentType = DiscoveryTypes.OmniRecommendationsContentType
local GameCollectionItemType = DiscoveryTypes.GameCollectionItemTypes.GameCollectionItemType
local DiscoveryEventErrorLogger = DiscoveryUtils.DiscoveryEventErrorLogger

local FFlagLuaAppEnableNxMRoduxApportioning = require(parent.SharedFlags).FFlagLuaAppEnableNxMRoduxApportioning

local FFlagLuaAppEnableOneByTwoTileFunnelTelemetry = require(parent.SharedFlags).FFlagLuaAppEnableOneByTwoTileFunnelTelemetry

local FFlagLuaAppEnableFlexibleFeatureTileVariants = require(parent.SharedFlags).FFlagLuaAppEnableFlexibleFeatureTileVariants

local FFlagLuaAppDropUnsupportedTwoByOneAdLinks = require(parent.SharedFlags).FFlagLuaAppDropUnsupportedTwoByOneAdLinks

local TopicContentsModel = {}

function TopicContentsModel.new()
	local v = {}

	v.entries = {}
	v.rowsRequested = 0
	v.hasMoreRows = false
	v.nextPageExclusiveStartId = 0
	v.updatedTimestamp = nil

	v.nextPageToken = ""

	return v
end

function TopicContentsModel.mock()
	local topicContentsModel = TopicContentsModel.new()

	topicContentsModel.entries = { TopicContentsEntryModel.mock() }
	topicContentsModel.rowsRequested = 1
	topicContentsModel.hasMoreRows = false
	topicContentsModel.nextPageExclusiveStartId = 0
	topicContentsModel.updatedTimestamp = nil

	topicContentsModel.nextPageToken = ""

	return topicContentsModel
end

function TopicContentsModel.fromData(data)
	local v = {}

	v.entries = data.entries
	v.rowsRequested = data.rowsRequested
	v.hasMoreRows = data.hasMoreRows
	v.nextPageExclusiveStartId = data.nextPageExclusiveStartId
	v.updatedTimestamp = data.updatedTimestamp

	v.nextPageToken = if data.nextPageToken then data.nextPageToken else ""

	return v
end

function TopicContentsModel.fromContentList(list, callback, callback2, updatedTimestamp: number?, p: string?)
	local topicContentsModel = TopicContentsModel.new()

	topicContentsModel.updatedTimestamp = updatedTimestamp
	topicContentsModel.entries = {}
	topicContentsModel.hasMoreRows = false
	if list then
		for _, item in ipairs(list) do
			if topicContentsModel.hasMoreRows then
				break
			end

			local topicContentsEntryModel = TopicContentsEntryModel.fromOmniRecommendations(
				item,
				if FFlagLuaAppEnableOneByTwoTileFunnelTelemetry then p else nil
			)

			topicContentsEntryModel:match(function(entry)
				if
					FFlagLuaAppEnableNxMRoduxApportioning
					and entry.componentType == GameCollectionItemType.OneByTwoTile
					and (not entry.primaryVideoAssetId or not entry.primaryImageAssetId)
				then
					DiscoveryEventErrorLogger.reportError(
						"TopicContentsModel_OneByTwoTileMissingAssets",
						"OneByTwoTile entry dropped: missing primaryVideoAssetId or primaryImageAssetId",
						{
							contentType = tostring(entry.contentType),
							hasVideo = entry.primaryVideoAssetId ~= nil,
							hasImage = entry.primaryImageAssetId ~= nil,
						}
					)
					return
				end

				if
					FFlagLuaAppEnableNxMRoduxApportioning
					and entry.contentType == OmniRecommendationsContentType.AdLink
				then
					if not entry.clickoutUrl or entry.clickoutUrl == "" then
						DiscoveryEventErrorLogger.reportError(
							"TopicContentsModel_AdLinkMissingClickoutUrl",
							"AdLink entry dropped: missing clickoutUrl"
						)
						return
					end

					if
						FFlagLuaAppDropUnsupportedTwoByOneAdLinks
						and not FFlagLuaAppEnableFlexibleFeatureTileVariants
						and entry.componentType == GameCollectionItemType.TwoByOneTile
					then
						DiscoveryEventErrorLogger.reportError(
							"TopicContentsModel_TwoByOneAdLinkUnsupported",
							"AdLink entry dropped: this client can't render 2x1 AdLinks"
						)
						return
					end

					if entry.universeId ~= nil then
						DiscoveryEventErrorLogger.reportError(
							"TopicContentsModel_AdLinkUnexpectedUniverseId",
							"AdLink entry unexpectedly has universe ID"
						)
					end
					table.insert(topicContentsModel.entries, entry)
					return
				end

				local contentType = item.contentType
				local result = callback(contentType)
				if result ~= nil then
					local entry2 = callback2(entry, result)
					if entry2 ~= nil then
						table.insert(topicContentsModel.entries, entry2)
					else
						topicContentsModel.hasMoreRows = true
					end
				end
			end)
				:matchError(function(message)
					warn(message)
				end)
		end
	end

	return topicContentsModel
end

return TopicContentsModel