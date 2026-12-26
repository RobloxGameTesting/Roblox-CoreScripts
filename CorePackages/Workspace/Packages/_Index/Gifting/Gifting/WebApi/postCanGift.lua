local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local Promise = require(parent.Promise)
local t = require(parent.t)

local CanGiftResponseModel = require(Gifting.Models.CanGiftResponseModel)
local GiftErrorModel = require(Gifting.Models.GiftErrorModel)
local fetchGifting = require(Gifting.WebApi.fetchGifting)
local Urls = require(Gifting.WebApi.Urls)
local Types = require(Gifting.Types)

local strictInterface = t.strictInterface({
	items = t.array(t.strictInterface({
		itemType = t.string,
		itemId = t.string,
	})),
})

local function postCanGift(body, network)
	local success, result = strictInterface(body)
	if not success then
		return Promise.reject(GiftErrorModel.invalidRequest(result))
	end

	return fetchGifting({
		network = network,
		method = "POST",
		url = Urls.canGift(),
		body = body,
		analyticsKey = "gifting.can-gift",
		decode = CanGiftResponseModel.format,
	})
end

return postCanGift