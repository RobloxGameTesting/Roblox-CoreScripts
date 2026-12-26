local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Http = require(parent.Http)
local t = require(parent.t)

local GamePermissionsStoreTypes = require(script.Parent.GamePermissionsStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local interface = t.interface({ permissions = t.map(t.string, t.boolean) })

local function decodeUniversePermissions(p)
	local v, v2 = interface(p)
	assert(v, `Invalid universe permissions response: {tostring(v2)}`)
	local permissions = p.permissions
	return {
		canEdit = permissions.canEdit == true,
		canEditOnBuild = permissions.canEditOnBuild == true,
		canPublish = permissions.canPublish == true,
		canMonetize = permissions.canMonetize == true,
		canViewAnalytics = permissions.canViewAnalytics == true,
		canPreview = permissions.canPreview == true,
		canAdvertise = permissions.canAdvertise == true,
		canViewOnCreatorHub = permissions.canViewOnCreatorHub == true,
	}
end

local function fetchUniversePermissions(p: number, options)
	local options2 = options or {}
	local baseUrl = options2.baseUrl or Http.Url.GROUPS_URL
	local fetched = fetch({
		network = options2.network,
		method = "GET",
		url = `{baseUrl}v2/universes/{p}/permissions/resolved`,
		analyticsKey = "groups.universe-permissions",
		decode = decodeUniversePermissions,
	})
	return asPromise(fetched)
end

return { fetchUniversePermissions = fetchUniversePermissions }