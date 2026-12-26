local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBuilder = require(parent.UrlBuilder)
local UrlBase = UrlBuilder.UrlBase

local withCsrfRetry = require(DataHydration.withCsrfRetry)
local FFlagBuildWithGroups = require(parent.SharedFlags).FFlagBuildWithGroups
local UniverseSearchStoreTypes = require(script.Parent.UniverseSearchStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function fetchUniverseSearch(data, options)
	local options2 = options or {}
	local baseUrl = options2.baseUrl or UrlBase.APIS

	if FFlagBuildWithGroups and data.creators ~= nil then
		local fetched = fetch({
			network = withCsrfRetry(options2.network or HttpClient.createRequestInternalNetwork()),
			method = "POST",
			url = baseUrl .. "/universes/v1/search",
			body = {
				creators = data.creators,
				surface = data.surface,
				search = data.search,
				isArchived = data.isArchived,
				isPublic = data.isPublic,
				isShared = data.isShared,
				isTeamCreateEnabled = data.isTeamCreateEnabled,
				sortParam = data.sortParam,
				sortOrder = data.sortOrder,
				needsAssetOptions = data.needsAssetOptions,
				limit = data.pageSize,
				cursor = data.cursor,
			},
			analyticsKey = "universes-search.multi-creator-search",
			decode = function(text)
				return text
			end,
		})
		return asPromise(fetched)
	end

	local v = {}
	if data.creatorType ~= nil then
		v.CreatorType = data.creatorType
	end
	if data.creatorTargetId ~= nil then
		v.CreatorTargetId = data.creatorTargetId
	end
	if data.surface ~= nil then
		v.Surface = data.surface
	end
	if data.search ~= nil then
		v.Search = data.search
	end
	if data.isArchived ~= nil then
		v.IsArchived = tostring(data.isArchived)
	end
	if data.isPublic ~= nil then
		v.IsPublic = tostring(data.isPublic)
	end
	if data.isShared ~= nil then
		v.IsShared = tostring(data.isShared)
	end
	if data.isTeamCreateEnabled ~= nil then
		v.IsTeamCreateEnabled = tostring(data.isTeamCreateEnabled)
	end
	if data.sortParam ~= nil then
		v.SortParam = data.sortParam
	end
	if data.sortOrder ~= nil then
		v.SortOrder = data.sortOrder
	end
	if data.needsAssetOptions ~= nil then
		v.NeedsAssetOptions = tostring(data.needsAssetOptions)
	end
	if data.pageIndex ~= nil then
		v.PageIndex = data.pageIndex
	end
	if data.pageSize ~= nil then
		v.PageSize = data.pageSize
	end

	local fetched = fetch({
		network = options2.network,
		method = "GET",
		url = UrlBuilder.UrlBuilder.addQueryString(baseUrl .. "/universes/v1/search", v),
		analyticsKey = "universes-search.search",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

return fetchUniverseSearch