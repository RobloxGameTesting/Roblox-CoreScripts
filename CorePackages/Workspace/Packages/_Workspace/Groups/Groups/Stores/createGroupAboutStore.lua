local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local DataHydration = require(parent.DataHydration)
local HttpClient = require(parent.HttpClient)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local function createGroupAboutStore(p)
	local network = if p then p.network else nil
	local urlBuilder = UrlBuilder.fromString("apis:profile-platform-api/v1/profiles/get")

	local dataCache = DataHydration.createDataCache()
	local dataResolver = DataHydration.createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		replaceItems = true,
		fetchFn = function(profileId: string, _)
			return HttpClient.asPromise(HttpClient.fetch({
				method = "POST",
				url = urlBuilder(),
				analyticsKey = "profilePlatform.getCommunityAbout",
				body = {
					profileId = tonumber(profileId),
					profileType = "Community",
					components = { { component = "About" } },
				},
				network = network,
				decode = function(p)
					if type(p) ~= "table" then
						error("Profile Platform's About response isn't a JSON object")
					end
					local components = p.components
					return if components and components.About then components.About else {}
				end,
			}))
		end,
	})

	return {
		getAbout = function(p: string)
			return (dataResolver.getCachedItem(p))
		end,
		fetchAbout = function(p: string, flag: boolean?)
			return if flag then dataResolver.refetchItem(p) else dataResolver.getAndFetchItem(p)
		end,
		isFetching = dataResolver.isRequestInQueueOrInFlight,
		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createGroupAboutStore