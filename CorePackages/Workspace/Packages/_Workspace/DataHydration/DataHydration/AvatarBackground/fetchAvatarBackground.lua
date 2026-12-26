local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)

local AvatarBackgroundStoreTypes = require(script.Parent.AvatarBackgroundStoreTypes)

local function parseAvatarBackground(p)
	local avatarConfigurations = if typeof(p) == "table" then p.avatarConfigurations else nil
	local background = if typeof(avatarConfigurations) == "table" then avatarConfigurations.background else nil
	local backgroundAsset = if typeof(background) == "table" then background.backgroundAsset else nil
	local id = if typeof(backgroundAsset) == "table" then tonumber(backgroundAsset.id) else nil
	return {
		assetId = if id and id > 0 then id else nil,
	}
end

local function fetchAvatarBackground(p: number, options)
	local options2 = options or {}
	local text = string.gsub(options2.baseUrl or Http.Url.AVATAR_URL, "/$", "")
	local fetched = HttpClient.fetch({
		network = options2.network,
		method = "GET",
		url = `{text}/v4/avatar/users/{p}?selectionTypes=Background`,
		analyticsKey = "avatar.avatar-background.get",
		decode = parseAvatarBackground,
	})
	return HttpClient.asPromise(fetched)
end

return fetchAvatarBackground