local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBuilder = require(parent.UrlBuilder)
local UrlBase = UrlBuilder.UrlBase

local withCsrfRetry = require(DataHydration.withCsrfRetry)
local ExperienceGenreStoreTypes = require(script.Parent.ExperienceGenreStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function resolveMutatingNetwork(options) -- 1 equivalent call inferred from this helper
	local options2 = options or {}

	return options2.network or withCsrfRetry(HttpClient.createRequestInternalNetwork())
end

local FetchExperienceGenre = {}

function FetchExperienceGenre.fetchExperienceGenre(universeId: number, options, options2)
	local options3 = options2 or {}
	local baseUrl = options3.baseUrl or UrlBase.APIS
	local options4 = options or {}

	local state = {
		universeId = universeId,
		genreTaxonomyVersion = options4.genreTaxonomyVersion or ExperienceGenreStoreTypes.DEFAULT_TAXONOMY_VERSION,
	}
	if options4.includeGenreTaxonomyVersion then
		state["responseOptions.includeGenreTaxonomyVersion"] = "true"
	end
	if options4.includeUpdateLockExpirationTime then
		state["responseOptions.includeUpdateLockExpirationTime"] = "true"
	end
	if options4.includeVerificationState then
		state["responseOptions.includeVerificationState"] = "true"
	end
	if options4.includeAppealState then
		state["responseOptions.includeAppealState"] = "true"
	end
	if options4.includeCreatorSelectedGenre then
		state["responseOptions.includeCreatorSelectedGenre"] = "true"
	end
	if options4.includeNotifyGenreChange then
		state["responseOptions.includeNotifyGenreChange"] = "true"
	end

	local fetched = fetch({
		network = options3.network,
		method = "GET",
		url = UrlBuilder.UrlBuilder.addQueryString(baseUrl .. "/experience-genre-api/v1/Creator/ExperienceGenre", state),
		analyticsKey = "experience-genre.get",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

function FetchExperienceGenre.setExperienceGenre(data, options)
	local options2 = options or {}
	local baseUrl = options2.baseUrl or UrlBase.APIS

	local body = {
		universeId = data.universeId,
		genre = data.genre,
		genreTaxonomyVersion = data.genreTaxonomyVersion or ExperienceGenreStoreTypes.DEFAULT_TAXONOMY_VERSION,
	}
	if data.responseOptions then
		body.responseOptions = data.responseOptions
	end

	local fetched = fetch({
		network = resolveMutatingNetwork(options), -- inferred equivalent call
		method = "POST",
		url = baseUrl .. "/experience-genre-api/v1/Creator/ExperienceGenre",
		body = body,
		analyticsKey = "experience-genre.set",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

return FetchExperienceGenre