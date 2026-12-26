local parent = script:FindFirstAncestor("GraphQLServer").Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local OmniFeedResolver = {}

local OmniFeedConnector = require(script.Parent.Parent.Parent.connectors.OmniFeed.OmniFeedConnector)

local findOmniFeedBySessionId = OmniFeedConnector.findOmniFeedBySessionId
local fetchMoreOmniRecommendationMetadata = OmniFeedConnector.fetchMoreOmniRecommendationMetadata

local generatedTypes = require(script.Parent.Parent.Parent.generatedTypes)

OmniFeedResolver.default = {
	OmniFeedItem = {
		experiences = function(p)
			if not p.metadata or not p.metadata.Game or not p.recommendations then
				return nil
			end
			local Game = p.metadata.Game
			local result = {}
			local recommendations = p.recommendations

			for _, recommendation in recommendations do
				if not recommendation.contentId then
					continue
				end
				local entry = Game[tostring(recommendation.contentId)]
				local contentMetadata = recommendation.contentMetadata
				local encryptedAdTrackingData
				if contentMetadata and contentMetadata.EncryptedAdTrackingData then
					encryptedAdTrackingData = contentMetadata.EncryptedAdTrackingData
				end

				if entry and entry.universeId then
					table.insert(result, {
						placeId = if entry.rootPlaceId then tostring(entry.rootPlaceId) else nil,
						name = entry.name,
						universeId = tostring(entry.universeId),
						totalUpVotes = entry.totalUpVotes,
						totalDownVotes = entry.totalDownVotes,
						playerCount = entry.playerCount,
						under9 = if entry.under9 then entry.under9 else false,
						under13 = if entry.under13 then entry.under13 else false,
						adId = encryptedAdTrackingData or "",
						isSponsored = encryptedAdTrackingData ~= nil and encryptedAdTrackingData ~= "",
					})
				end
			end

			return result
		end,
	},
	OmniFeedMetadata = {
		GameJSON = function(value)
			return value.Game
		end,
		CatalogAssetJSON = function(value)
			return value.CatalogAsset
		end,
		CatalogBundleJSON = function(value)
			return value.CatalogBundle
		end,
		RecommendedFriendJSON = function(value)
			return value.RecommendedFriend
		end,
	},
	OmniFeed = {
		metadata = function(p)
			return p.contentMetadata
		end,
		sortsExpirationTime = function(p)
			if not p.sortsRefreshInterval then
				return nil
			end
			return math.floor(tick()) + p.sortsRefreshInterval
		end,
		recommendationsId = function(p)
			return p.requestId
		end,
		globalLayoutData = function(p)
			return p.globalLayoutData
		end,
		sorts = function(p)
			if not p.sorts then
				return nil
			end

			local mapped = Array.map(p.sorts, function(sort)
				return {
					topic = sort.topic,
					topicId = sort.topicId,
					treatmentType = sort.treatmentType,
					recommendations = sort.recommendationList,

					metadata = p.contentMetadata,
				}
			end)
			return mapped
		end,
	},
	OmniFeedItemWithMetadata = {
		metadata = function(p)
			return p.contentMetadata
		end,
		sort = function(data)
			return {
				topicId = data.topicId,

				metadata = data.contentMetadata,
				recommendations = data.recommendations,
			}
		end,
	},
	Query = {
		omniFeed = function(_, p, p2)
			return findOmniFeedBySessionId(p, p2.fetchImpl)
		end,
		refreshOmniFeedItem = function(_, p, p2)
			return fetchMoreOmniRecommendationMetadata(p, p2.fetchImpl)
		end,
	},
}

return OmniFeedResolver