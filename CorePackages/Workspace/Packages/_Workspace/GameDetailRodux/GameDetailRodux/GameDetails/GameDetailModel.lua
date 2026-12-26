local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local DateTime = require(parent.Time).DateTime

local getZendeskUrl = require(parent.DiscoveryUtils).getZendeskUrl
local FFlagLuaAppEdpNonSduiBuildAttribution = require(parent.SharedFlags).FFlagLuaAppEdpNonSduiBuildAttribution

local GameDetailModel = {}

function GameDetailModel.new()
	return {}
end

function GameDetailModel.mock(id, name, maxPlayers)
	local gameDetailModel = GameDetailModel.new()

	local dateTime = DateTime.new()
	local dateTime2 = DateTime.fromUnixTimestamp(dateTime:GetUnixTimestamp() + 60)

	gameDetailModel.id = id
	gameDetailModel.rootPlaceId = "370731277"
	gameDetailModel.name = name
	gameDetailModel.description = "This is MeepCity"
	gameDetailModel.creator = {
		id = 123247,
		name = "alexnewtron",
		type = "User",
		isRNVAccount = false,
		hasVerifiedBadge = false,
	}
	gameDetailModel.price = nil
	gameDetailModel.isExperimental = false
	gameDetailModel.allowedGearGenres = { "TownAndCity" }
	gameDetailModel.allowedGearCategories = {}
	gameDetailModel.playing = 49252
	gameDetailModel.visits = 2358954901
	gameDetailModel.maxPlayers = maxPlayers or 110
	gameDetailModel.created = dateTime:GetIsoDate()
	gameDetailModel.updated = dateTime2:GetIsoDate()
	gameDetailModel.studioAccessToApisAllowed = true
	gameDetailModel.universeAvatarType = "MorphToR15"
	gameDetailModel.genre = "Town and City"
	gameDetailModel.genre_l1 = "Test Genre"
	gameDetailModel.genre_l2 = "Test Subgenre"
	return gameDetailModel
end

function GameDetailModel.fromJsonData(data)
	local gameDetailModel = GameDetailModel.new()

	gameDetailModel.id = tostring(data.id)
	gameDetailModel.rootPlaceId = tostring(data.rootPlaceId)
	gameDetailModel.name = data.name
	gameDetailModel.description = data.description
	gameDetailModel.creator = {
		id = data.creator.id,
		name = data.creator.name,
		type = data.creator.type,
		isRNVAccount = data.creator.isRNVAccount,
		hasVerifiedBadge = data.creator.hasVerifiedBadge,
	}
	gameDetailModel.price = data.price
	gameDetailModel.isExperimental = data.isExperimental
	gameDetailModel.allowedGearGenres = data.allowedGearGenres
	gameDetailModel.allowedGearCategories = data.allowedGearCategories
	gameDetailModel.playing = data.playing
	gameDetailModel.visits = data.visits
	gameDetailModel.maxPlayers = data.maxPlayers
	gameDetailModel.created = data.created
	gameDetailModel.updated = data.updated
	gameDetailModel.studioAccessToApisAllowed = data.studioAccessToApisAllowed
	gameDetailModel.universeAvatarType = data.universeAvatarType
	gameDetailModel.genre = data.genre
	gameDetailModel.genre_l1 = data.genre_l1
	gameDetailModel.genre_l2 = data.genre_l2
	gameDetailModel.licenseDescription = data.licenseDescription

	gameDetailModel.localizedFiatPrice = data.localizedFiatPrice

	gameDetailModel.refundLink = data.refundLink

	if data.refundPolicy then
		gameDetailModel.refundPolicy = {
			policyText = data.refundPolicy.policyText,
			learnMoreUrl = getZendeskUrl(
				data.refundPolicy.learnMoreBaseUrl,
				data.refundPolicy.locale,
				data.refundPolicy.articleId
			),
		}
	end

	if FFlagLuaAppEdpNonSduiBuildAttribution then
		gameDetailModel.creationSource = data.creationSource
	end

	return gameDetailModel
end

return GameDetailModel