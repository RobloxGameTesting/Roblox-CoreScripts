local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local Promise = require(parent.Promise)
local t = require(parent.t)

local GiftErrorModel = require(Gifting.Models.GiftErrorModel)
local PendingGiftsResponseModel = require(Gifting.Models.PendingGiftsResponseModel)
local fetchGifting = require(Gifting.WebApi.fetchGifting)
local Urls = require(Gifting.WebApi.Urls)
local Types = require(Gifting.Types)

local optional = t.optional(t.intersection(t.integer, t.numberPositive))

local function getPendingGifts(p: number?, p2: string?, network)
	local success, result = optional(p)
	if not success then
		return Promise.reject(GiftErrorModel.invalidRequest(`limit: {result}`))
	end

	return fetchGifting({
		network = network,
		method = "GET",
		url = Urls.pending(p, p2),
		analyticsKey = "gifting.pending",
		decode = PendingGiftsResponseModel.format,
	})
end

return getPendingGifts