local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local HttpService = game:GetService("HttpService")

local parent = AvatarExperienceCatalog.Parent
local Http = require(parent.Http)
local Url = Http.Url
local LuauPolyfill = require(parent.LuauPolyfill)

local function createMakeupLook(callback, value)
	local text = `{Url.AVATAR_URL}v3/outfits/create`
	local v, v2 = callback(text, "POST", { postBody = HttpService:JSONEncode(value) })

	return v, v2
end

return createMakeupLook