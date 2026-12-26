local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)

local AvatarInventoryStoreTypes = require(script.Parent.AvatarInventoryStoreTypes)

local function parseCurrentAvatarResponse(options)
	if typeof(options) ~= "table" then
		error("AvatarInventory: the current avatar response isn't an object")
	end

	return {
		playerAvatarType = options.playerAvatarType or "R15",
		bodyColor3s = options.bodyColor3s or {},
		scales = options.scales or {},
		assets = options.assets or {},
		emotes = options.emotes or {},
	}
end

local function fetchCurrentAvatar(options)
	local options2 = options or {}
	local text = string.gsub(options2.baseUrl or Http.Url.AVATAR_URL, "/$", "")
	local fetched = HttpClient.fetch({
		network = options2.network,
		method = "GET",
		url = `{text}/v2/avatar/avatar`,
		analyticsKey = "avatar.avatar.get",
		decode = parseCurrentAvatarResponse,
	})
	return HttpClient.asPromise(fetched)
end

return fetchCurrentAvatar