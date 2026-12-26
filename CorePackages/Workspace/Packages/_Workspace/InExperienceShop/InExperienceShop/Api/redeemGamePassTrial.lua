local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Http = require(parent.Http)
local Url = Http.Url
local HttpClient = require(parent.HttpClient)

local asPromise = HttpClient.asPromise
local createRequest = HttpClient.createRequest
local createRequestInternalNetwork = HttpClient.createRequestInternalNetwork
local decodeJson = HttpClient.decodeJson
local encodeRaw = HttpClient.encodeRaw

local getShopPurchasePayload = require(InExperienceShop.Utils.getShopPurchasePayload)

local function redeemGamePassTrial(p: number)
	local request = createRequest({
		networkImpl = createRequestInternalNetwork(),
		method = "POST",
		url = `{Url.APIS_URL}game-passes/v1/game-passes/{p}/trial:redeem`,
		body = getShopPurchasePayload(),
		headers = {},
		encode = encodeRaw("application/json"),
		decode = decodeJson(function(p)
			return p
		end),
		analyticsKey = "game-passes.redeem-trial",
	})
	return asPromise(request)
end

return { redeemGamePassTrial = redeemGamePassTrial }