local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)

local FFlagAXAvatarWorkshopDecodeStringOutfitId = require(AvatarWorkshop.Flags.FFlagAXAvatarWorkshopDecodeStringOutfitId)
local createOutfitRequestFromAvatarState = require(AvatarWorkshop.Utils.createOutfitRequestFromAvatarState)

local url = `{Http.Url.AVATAR_URL}v4/outfits/create`

local function decodeOutfitId(p) -- 1 equivalent call inferred from this helper
	local id = if p then p.id else nil
	return if typeof(id) == "number" then id else nil
end

local function decodeOutfitIdFromString(p)
	if typeof(p) ~= "table" then
		return nil
	end
	local id = p.id
	if typeof(id) == "string" then
		local v = if string.match(id, "^%d+$") then tonumber(id) else nil
		return if v and v < 9007199254740992 then v else nil
	end
	return decodeOutfitId(p) -- inferred equivalent call
end

local function postCreateOutfit(body, network)
	return HttpClient.asPromise(HttpClient.fetch({
		network = network,
		method = "POST",
		url = url,
		body = body,
		legacy = true,
		decode = if FFlagAXAvatarWorkshopDecodeStringOutfitId then decodeOutfitIdFromString else decodeOutfitId,
		analyticsKey = "avatar.outfits.create.post",
		retry = false,
	}))
end

return postCreateOutfit