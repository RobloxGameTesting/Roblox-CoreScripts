local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local Url = Http.Url

local urlBuilder = UrlBuilder.new({
	base = Url.FOLLOWINGS_URL,
	path = "v1/users/universes/status",
})

local function buildFollowingStatusUrl(userId: string, universeId: string)
	return UrlBuilder.new({
		base = Url.FOLLOWINGS_URL,
		path = "v1/users/{userId}/universes/{universeId}/status",
	})({
		userId = userId,
		universeId = universeId,
	})
end

local urlBuilder2 = UrlBuilder.new({
	base = Url.FOLLOWINGS_URL,
	path = "v1/users/universes/",
})

local function buildFollowingUpdateUrl(userId: string, universeId: string)
	return UrlBuilder.new({
		base = Url.FOLLOWINGS_URL,
		path = "v1/users/{userId}/universes/{universeId}",
	})({
		userId = userId,
		universeId = universeId,
	})
end

return {
	buildFollowingStatusUrl = buildFollowingStatusUrl,
	buildFollowingUpdateUrl = buildFollowingUpdateUrl,
	FOLLOWING_UPDATE_URL = urlBuilder2,
	FOLLOWING_STATUS_URL = urlBuilder,
}