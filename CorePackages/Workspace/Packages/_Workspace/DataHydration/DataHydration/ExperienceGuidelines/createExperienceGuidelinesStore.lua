local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local createSingleEntityResolver = require(DataHydration.createSingleEntityResolver)

local FFlagExperienceGuidelinesRatingDisplayStore = require(DataHydration.Flags.FFlagExperienceGuidelinesRatingDisplayStore)

local createRatingDisplayResolver = require(script.Parent.createRatingDisplayResolver)
local fetchExperienceGuidelines = require(script.Parent.fetchExperienceGuidelines)
local syncGuidelinesAgeToGameStores = require(script.Parent.syncGuidelinesAgeToGameStores).syncGuidelinesAgeToGameStores
local ExperienceGuidelinesStoreTypes = require(script.Parent.ExperienceGuidelinesStoreTypes)

local function createExperienceGuidelinesStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl }

	local singleEntityResolver = createSingleEntityResolver(function(p: number)
		return fetchExperienceGuidelines.fetchDetailedGuidelines(p, v)
			:andThen(function(p2)
				syncGuidelinesAgeToGameStores(p, p2)
				return p2
			end)
	end)

	local function refreshDetailedGuidelines(p: number)
		return fetchExperienceGuidelines.fetchDetailedGuidelines(p, v)
			:andThen(function(p2)
				singleEntityResolver.cache.replaceItem(tostring(p), p2)
				syncGuidelinesAgeToGameStores(p, p2)
				return p2
			end)
	end

	local ratingDisplayResolver =
		if FFlagExperienceGuidelinesRatingDisplayStore then createRatingDisplayResolver(v) else nil

	return {
		getDetailedGuidelines = singleEntityResolver.get,
		fetchDetailedGuidelines = singleEntityResolver.fetch,
		refreshDetailedGuidelines = refreshDetailedGuidelines,
		getAndFetchDetailedGuidelines = singleEntityResolver.getAndFetch,
		updateDetailedGuidelines = function(p: number, p2)
			singleEntityResolver.update(p, p2)
			syncGuidelinesAgeToGameStores(p, p2)
		end,
		getRatingDisplay =
			if FFlagExperienceGuidelinesRatingDisplayStore then ratingDisplayResolver.getRatingDisplay else nil,

		getAndFetchRatingDisplay =
			if FFlagExperienceGuidelinesRatingDisplayStore then ratingDisplayResolver.getAndFetchRatingDisplay else nil,

		getAndFetchRatingDisplays =
			if FFlagExperienceGuidelinesRatingDisplayStore then ratingDisplayResolver.getAndFetchRatingDisplays else nil,

		fetchRatingDisplay =
			if FFlagExperienceGuidelinesRatingDisplayStore then ratingDisplayResolver.fetchRatingDisplay else nil,

		getRatingDisplayAccountResetGeneration =
			if FFlagExperienceGuidelinesRatingDisplayStore then ratingDisplayResolver.getAccountResetGeneration else nil,

		clear = if FFlagExperienceGuidelinesRatingDisplayStore
			then function()
				singleEntityResolver.clear()
				ratingDisplayResolver.clear()
			end
			else singleEntityResolver.clear,
		dispose = if FFlagExperienceGuidelinesRatingDisplayStore
			then function()
				singleEntityResolver.dispose()
				ratingDisplayResolver.dispose()
			end
			else singleEntityResolver.dispose,
	}
end

return createExperienceGuidelinesStore