local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local getGameInfoStore = require(DataHydration.Game.GameInfo.getGameInfoStore)
local getAgeRecommendationStore = require(DataHydration.Game.AgeRecommendations.getAgeRecommendationStore)

local FFlagLuaAppDataHydrationUpdateItem = require(parent.SharedFlags).FFlagLuaAppDataHydrationUpdateItem

local ExperienceGuidelinesStoreTypes = require(script.Parent.ExperienceGuidelinesStoreTypes)

local function syncGuidelinesAgeToGameStores(seconds: number, p)
	local ageRecommendationDetails = p.ageRecommendationDetails
	local ageRecommendationSummary = ageRecommendationDetails and ageRecommendationDetails.ageRecommendationSummary
	local ageRecommendation = ageRecommendationSummary and ageRecommendationSummary.ageRecommendation
	if not ageRecommendation then
		return
	end

	local text = tostring(seconds)

	if FFlagLuaAppDataHydrationUpdateItem then
		local gameInfoStore = getGameInfoStore(false)
		gameInfoStore.updateGameInfo(text, {
			gameMinimumAge = ageRecommendation.minimumAge,
			gameAgeDisplayName = ageRecommendation.displayName,
			contentMaturity = ageRecommendation.contentMaturity,
		})
	end

	local ageRecommendationStore = getAgeRecommendationStore(false)
	ageRecommendationStore.updateAgeRecommendations({
		[text] = {
			displayName = ageRecommendation.displayName,
			displayNameWithHeaderShort = ageRecommendation.displayNameWithHeaderShort,
			igrsRating = ageRecommendation.igrsRating,
			igrsRatingDisplayMessage = ageRecommendation.igrsRatingDisplayMessage,
		},
	})
end

return { syncGuidelinesAgeToGameStores = syncGuidelinesAgeToGameStores }