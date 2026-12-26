local FetchStatusRodux = script:FindFirstAncestor("FetchStatusRodux")
local SetFetchStatus = require(FetchStatusRodux.SetFetchStatus)
local FetchStatusNamespace = require(FetchStatusRodux.FetchStatusNamespace)

local parent = FetchStatusRodux.Parent
local retrievalStatus = require(parent.Http).Enum.RetrievalStatus
local DiscoveryTypes = require(parent.DiscoveryTypes)

local FFlagLuaAppSortDeeplinkFix = require(parent.SharedFlags).FFlagLuaAppSortDeeplinkFix

local function initializeFetchStatus()
	return {
		[FetchStatusNamespace.GameSortToken] = {
			Games = retrievalStatus.NotStarted,
			HomeGames = retrievalStatus.NotStarted,
			GamesSeeAll = retrievalStatus.NotStarted,
			GamesList = if FFlagLuaAppSortDeeplinkFix then retrievalStatus.NotStarted else nil,
		},
		[FetchStatusNamespace.GameSorts] = {},
		[FetchStatusNamespace.OmniRecommendations] = {},
		[FetchStatusNamespace.SearchLandingPage] = {},
	}
end

local function reducer(dict, data)
	dict = dict or initializeFetchStatus()

	if data.type == SetFetchStatus.name then
		assert(dict, "state should always exist, assert for linter")
		local fetchNamespace = data.fetchNamespace
		local fetchKey = data.fetchKey
		assert(fetchNamespace, "SetFetchStatus does not have a valid fetch namespace")
		assert(fetchKey, `SetFetchStatus does not have a valid fetch key for namespace {fetchNamespace}`)

		local entry = dict[fetchNamespace]
		if not entry then
			warn(`No namespace {fetchNamespace} defined in FetchStatusReducer for action`)
			return dict
		end
		assert(entry, "namespaceState should always exist, assert for linter")

		local clone = table.clone(entry)
		clone[fetchKey] = data.fetchStatus

		local clone2 = table.clone(dict)
		clone2[fetchNamespace] = clone
		return clone2
	end

	return dict
end

return {
	key = "FetchStatusKey",
	reducer = reducer,
}