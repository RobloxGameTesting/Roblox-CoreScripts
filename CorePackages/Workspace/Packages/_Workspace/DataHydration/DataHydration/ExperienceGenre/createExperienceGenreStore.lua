local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local createSingleEntityResolver = require(DataHydration.createSingleEntityResolver)

local fetchExperienceGenre = require(script.Parent.fetchExperienceGenre)
local syncExperienceGenreToGameInfo = require(script.Parent.syncExperienceGenreToGameInfo).syncExperienceGenreToGameInfo
local ExperienceGenreStoreTypes = require(script.Parent.ExperienceGenreStoreTypes)

local v = {
	includeGenreTaxonomyVersion = true,
	includeUpdateLockExpirationTime = true,
	includeVerificationState = true,
	includeAppealState = true,
	includeCreatorSelectedGenre = true,
	includeNotifyGenreChange = true,
}

local function createExperienceGenreStore(options)
	local options2 = options or {}
	local v2 = { network = options2.network, baseUrl = options2.baseUrl }
	local defaultGetOptions = options2.defaultGetOptions or v

	local singleEntityResolver = createSingleEntityResolver(function(p: number)
		return fetchExperienceGenre.fetchExperienceGenre(p, defaultGetOptions, v2)
	end)

	local function setExperienceGenre(experienceGenre)
		return fetchExperienceGenre.setExperienceGenre(experienceGenre, v2):andThen(function(p)
			singleEntityResolver.update(experienceGenre.universeId, p)

			syncExperienceGenreToGameInfo(experienceGenre.universeId, nil, p.genre)
			return p
		end)
	end

	return {
		getExperienceGenre = singleEntityResolver.get,
		fetchExperienceGenre = singleEntityResolver.fetch,
		getAndFetchExperienceGenre = singleEntityResolver.getAndFetch,
		setExperienceGenre = setExperienceGenre,
		updateExperienceGenre = singleEntityResolver.update,
		clear = singleEntityResolver.clear,
		dispose = singleEntityResolver.dispose,
	}
end

return createExperienceGenreStore