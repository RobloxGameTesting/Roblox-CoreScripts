local GameInfosRodux = script:FindFirstAncestor("GameInfosRodux")
local parent = GameInfosRodux.Parent

local Cryo = require(parent.Cryo)
local DataHydration = require(parent.DataHydration)
local DiscoveryTypes = require(parent.DiscoveryTypes)
local tutils = require(parent.tutils)

local FFlagLuaAppNonSduiEmphasisTileIarcRatingIcon = require(parent.SharedFlags).FFlagLuaAppNonSduiEmphasisTileIarcRatingIcon

local FFlagLuaAppNonSduiStandardTileIarcRatingIcon = require(parent.SharedFlags).FFlagLuaAppNonSduiStandardTileIarcRatingIcon
local v =
	if FFlagLuaAppNonSduiEmphasisTileIarcRatingIcon or FFlagLuaAppNonSduiStandardTileIarcRatingIcon then true else nil
local v2 = { creator = true }

local function toStoreItem(data)
	return {
		universeId = data.universeId,
		rootPlaceId = data.placeId,
		name = data.name,
		playerCount = data.playerCount,
		contentMaturity = data.contentMaturity,
		gameMinimumAge = data.minimumAge,
		gameAgeDisplayName = data.ageRecommendationDisplayName,
		creator = if data.creatorId or data.creatorName
			then {
				id = data.creatorId,
				name = data.creatorName,
			}
			else nil,

		ratingAuthority = if v then data.ratingAuthority else nil,
		ageRatingDisplayText = if v then data.ageRatingDisplayText else nil,
		ratingMinimizedIconContentId = if v then data.ratingMinimizedIconContentId else nil,

		ratingMinimizedIconAspectRatio = if v then data.ratingMinimizedIconAspectRatio else nil,

		ratingFullIconContentId = if v then data.ratingFullIconContentId else nil,
		ratingFullIconAspectRatio = if v then data.ratingFullIconAspectRatio else nil,
	}
end

local function isUnchanged(data, storeItem) -- 1 equivalent call inferred from this helper
	if not data then
		return false
	end

	if not tutils.shallowEqual(data, Cryo.Dictionary.join(data, storeItem), v2) then
		return false
	end

	local creator = storeItem.creator
	if creator == nil then
		return true
	end

	return tutils.shallowEqual(data.creator, creator)
end

local function syncVotesToStore(items)
	local votesStore = DataHydration.Game.getVotesStore(false)

	local dict = {}
	local flag = false

	for k, item in items do
		local totalUpVotes = item.totalUpVotes
		local totalDownVotes = item.totalDownVotes

		if totalUpVotes ~= nil and totalDownVotes ~= nil then
			local vote = votesStore.getVote(k)
			local data = vote and vote.data(false)

			if not data or data.upVotes ~= totalUpVotes or data.downVotes ~= totalDownVotes then
				dict[k] = { upVotes = totalUpVotes, downVotes = totalDownVotes }
				flag = true
			end
		end
	end

	if flag then
		votesStore.updateVoteItems(dict)
	end
end

local function syncGameInfosToStore(items)
	local gameInfoStore = DataHydration.Game.getGameInfoStore(false)

	local storeItems = {}
	local flag = false

	for k, item in items do
		local storeItem = toStoreItem(item)
		local gameInfo = gameInfoStore.getGameInfo(k)
		local data = if gameInfo then gameInfo.data(false) else nil

		local creator = if data then data.creator else nil
		if creator and storeItem.creator then
			storeItem.creator = Cryo.Dictionary.join(creator, storeItem.creator)
		end
		if not isUnchanged(data, storeItem) then -- inferred equivalent call
			storeItems[k] = storeItem
			flag = true
		end
	end

	if flag then
		gameInfoStore.updateGameInfos(storeItems, false)
	end

	syncVotesToStore(items)
end

return syncGameInfosToStore