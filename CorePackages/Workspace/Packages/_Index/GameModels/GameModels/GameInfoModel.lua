local GameModels = script:FindFirstAncestor("GameModels")
local parent = GameModels.Parent
local Result = require(parent.Result)
local trim = require(parent.LuauPolyfill).String.trim
local DiscoveryTypes = require(parent.DiscoveryTypes)

local FFlagEnableTopSongsSort = require(parent.SharedFlags).FFlagEnableTopSongsSort

local FFlagLuaAppNonSduiEmphasisTileIarcRatingIcon = require(parent.SharedFlags).FFlagLuaAppNonSduiEmphasisTileIarcRatingIcon

local FFlagLuaAppNonSduiStandardTileIarcRatingIcon = require(parent.SharedFlags).FFlagLuaAppNonSduiStandardTileIarcRatingIcon

local GameInfoModel = {}

function GameInfoModel.new(universeId: string, placeId: string, value: string)
	return {
		universeId = universeId,
		placeId = placeId,
		name = trim(value),
	}
end

function GameInfoModel._fromSharedJson(gameInfoModel, data)
	gameInfoModel.ageRecommendationDisplayName = data.ageRecommendationDisplayName
	gameInfoModel.minimumAge = data.minimumAge
	gameInfoModel.contentMaturity = data.contentMaturity
	gameInfoModel.playerCount = data.playerCount
	if data.primaryMediaAsset and data.primaryMediaAsset.wideImageAssetId then
		gameInfoModel.primaryWideAssetId = tostring(data.primaryMediaAsset.wideImageAssetId)
	else
		gameInfoModel.primaryWideAssetId = nil
	end

	if data.primaryMediaAsset and data.primaryMediaAsset.wideImageListId then
		gameInfoModel.primaryWideListId = tostring(data.primaryMediaAsset.wideImageListId)
	else
		gameInfoModel.primaryWideListId = nil
	end

	gameInfoModel.totalDownVotes = data.totalDownVotes
	gameInfoModel.totalUpVotes = data.totalUpVotes
	gameInfoModel.defaultLayoutData = data.defaultLayoutData
	gameInfoModel.layoutDataBySort = data.layoutDataBySort
	if FFlagLuaAppNonSduiEmphasisTileIarcRatingIcon or FFlagLuaAppNonSduiStandardTileIarcRatingIcon then
		gameInfoModel.ratingAuthority = data.ratingAuthority
		gameInfoModel.ageRatingDisplayText = data.ageRatingDisplayText
		gameInfoModel.ratingMinimizedIconContentId = data.ratingMinimizedIconContentId
		gameInfoModel.ratingMinimizedIconAspectRatio = data.ratingMinimizedIconAspectRatio
		gameInfoModel.ratingFullIconContentId = data.ratingFullIconContentId
		gameInfoModel.ratingFullIconAspectRatio = data.ratingFullIconAspectRatio
	end
end

function GameInfoModel.mock()
	local gameInfoModel = GameInfoModel.new("149757", "10395446", "test")

	GameInfoModel._fromSharedJson(gameInfoModel, {
		ageRecommendationDisplayName = "Ages 13+",
		minimumAge = 13,
		contentMaturity = "moderate",
		playerCount = 5,
		primaryMediaAsset = { wideImageAssetId = "12046435434" },
		totalDownVotes = 2564,
		totalUpVotes = 10970,
	})

	gameInfoModel.creatorId = "22915773"
	gameInfoModel.creatorName = "Jaegerblox"

	gameInfoModel.defaultLayoutData = {}
	gameInfoModel.friendActivityTitle = "Friend Activity"
	gameInfoModel.friendVisitedString = "1 Friend visited"
	gameInfoModel.friendVisits = {
		{ userId = "1894536079" },
	}
	gameInfoModel.layoutDataBySort = {}

	return gameInfoModel
end

function GameInfoModel.fromGamesApi(data)
	if type(data.universeId) ~= "number" and type(data.universeId) ~= "string" then
		return Result.error("GameInfoModel.fromGamesApi expects universeId to be a number or a string")
	end
	if type(data.placeId) ~= "number" and type(data.placeId) ~= "string" then
		return Result.error("GameInfoModel.fromGamesApi expects placeId to be a number or a string")
	end
	if type(data.creatorId) ~= "number" and type(data.creatorId) ~= "string" then
		return Result.error("GameInfoModel.fromGamesApi expects creatorId to be a number or a string")
	end

	local gameInfoModel = GameInfoModel.new(tostring(data.universeId), tostring(data.placeId), data.name)
	GameInfoModel._fromSharedJson(gameInfoModel, data)
	gameInfoModel.creatorId = tostring(data.creatorId)
	gameInfoModel.creatorName = data.creatorName

	return Result.success(gameInfoModel)
end

function GameInfoModel.fromExperienceApi(data)
	if type(data.universeId) ~= "number" and type(data.universeId) ~= "string" then
		return Result.error("Game.fromJsonData expects universeId to be a number or a string")
	end
	if type(data.rootPlaceId) ~= "number" and type(data.rootPlaceId) ~= "string" then
		return Result.error("Game.fromJsonData expects placeId to be a number or a string")
	end

	local gameInfoModel = GameInfoModel.new(tostring(data.universeId), tostring(data.rootPlaceId), data.name)
	GameInfoModel._fromSharedJson(gameInfoModel, data)

	return Result.success(gameInfoModel)
end

function GameInfoModel.fromOmniApi(data)
	if type(data.universeId) ~= "number" and type(data.universeId) ~= "string" then
		return Result.error("DiscoveryGame.fromJsonData expects universeId to be a number or a string")
	end
	if type(data.rootPlaceId) ~= "number" and type(data.rootPlaceId) ~= "string" then
		return Result.error("DiscoveryGame.fromJsonData expects rootPlaceId to be a number or a string")
	end

	local gameInfoModel = GameInfoModel.new(tostring(data.universeId), tostring(data.rootPlaceId), data.name)
	GameInfoModel._fromSharedJson(gameInfoModel, data)
	gameInfoModel.friendActivityTitle = data.friendActivityTitle
	gameInfoModel.friendVisitedString = data.friendVisitedString
	gameInfoModel.friendVisits = data.friendVisits
	gameInfoModel.navigationUniverseId = if data.navigationUid then tostring(data.navigationUid) else nil

	return Result.success(gameInfoModel)
end

function GameInfoModel.fromOmniAutocompleteApi(data)
	if type(data.universeId) ~= "number" and type(data.universeId) ~= "string" then
		return Result.error("GameInfoModel.fromOmniAutocompleteApi expects universeId to be a number or a string")
	end
	if type(data.rootPlaceId) ~= "number" and type(data.rootPlaceId) ~= "string" then
		return Result.error("GameInfoModel.fromOmniAutocompleteApi expects placeId to be a number or a string")
	end

	local gameInfoModel = GameInfoModel.new(tostring(data.universeId), tostring(data.rootPlaceId), data.name)
	GameInfoModel._fromSharedJson(gameInfoModel, data)

	return Result.success(gameInfoModel)
end

function GameInfoModel.fromSearchApi(data)
	if type(data.universeId) ~= "number" and type(data.universeId) ~= "string" then
		return Result.error("GameInfoModel.fromSearchApi expects universeId to be a number or a string")
	end
	if type(data.rootPlaceId) ~= "number" and type(data.rootPlaceId) ~= "string" then
		return Result.error("GameInfoModel.fromSearchApi expects rootPlaceId to be a number or a string")
	end
	if type(data.creatorId) ~= "number" and type(data.creatorId) ~= "string" then
		return Result.error("GameInfoModel.fromSearchApi expects creatorId to be a number or a string")
	end

	local gameInfoModel = GameInfoModel.new(tostring(data.universeId), tostring(data.rootPlaceId), data.name)
	GameInfoModel._fromSharedJson(gameInfoModel, data)
	gameInfoModel.creatorId = tostring(data.creatorId)
	gameInfoModel.creatorName = data.creatorName

	return Result.success(gameInfoModel)
end

if FFlagEnableTopSongsSort then
	function GameInfoModel.fromMusicDiscoveryApi(data)
		if type(data.universeId) ~= "number" and type(data.universeId) ~= "string" then
			return Result.error("GameInfoModel.fromMusicDiscoveryApi expects universeId to be a number or a string")
		end
		if type(data.rootPlaceId) ~= "number" and type(data.rootPlaceId) ~= "string" then
			return Result.error("GameInfoModel.fromMusicDiscoveryApi expects rootPlaceId to be a number or a string")
		end

		local gameInfoModel = GameInfoModel.new(tostring(data.universeId), tostring(data.rootPlaceId), data.name)
		gameInfoModel.playerCount = data.playerCount
		gameInfoModel.totalDownVotes = data.downVotes
		gameInfoModel.totalUpVotes = data.upVotes

		return Result.success(gameInfoModel)
	end
end

return GameInfoModel