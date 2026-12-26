local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local HttpService = game:GetService("HttpService")

local parent = GamePlayButton.Parent
local Url = require(parent.Http).Url

local function FiatPaidAccessPostPreparePurchaseRequest(callback, root_place_id, expected_base_price_id)
	local text = string.format("%s/fiat-paid-access-service/v1/purchase", Url.APIS_URL)

	local value = {}
	value.expected_base_price_id = expected_base_price_id
	value.root_place_id = root_place_id
	return callback(text, "POST", { postBody = HttpService:JSONEncode(value) })
end

return FiatPaidAccessPostPreparePurchaseRequest