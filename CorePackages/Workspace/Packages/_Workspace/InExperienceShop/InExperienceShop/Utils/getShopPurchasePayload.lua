local HttpService = game:GetService("HttpService")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local FFlagCategoryLoggingInShopPurchase = require(InExperienceShop.Flags.FFlagCategoryLoggingInShopPurchase)
local FFlagEnableNotificationsBuyModalSurface = require(InExperienceShop.Flags.FFlagEnableNotificationsBuyModalSurface)

local Types = require(InExperienceShop.Types)

local pattern = HttpService:JSONEncode("__SHOP_PURCHASE_LOCATION__")

local list = {
	"categoryGroup",
	"categoryPosition",
	"gridPositionRow",
	"gridPositionColumn",
	"categoryName",
	"stableCategoryId",
}

local function encodeLocation(dict): string -- 1 equivalent call inferred from this helper
	local texts = { `"locationType":{HttpService:JSONEncode("personalizedShop")}` }
	if dict ~= nil then
		for _, value in list do
			local value2 = dict[value]
			if value2 ~= nil then
				table.insert(texts, `{HttpService:JSONEncode(value)}:{HttpService:JSONEncode(value2)}`)
			end
		end
	end
	return "{" .. table.concat(texts, ",") .. "}"
end

local function encodePayload(p)
	local text = HttpService:JSONEncode({
		surface = {
			scopeType = "inExperience",
			universeId = game.GameId,
			placeId = game.PlaceId,
			location = "__SHOP_PURCHASE_LOCATION__",
		},
	})
	local start, finish = string.find(text, pattern, 1, true)
	assert(start ~= nil and finish ~= nil, "location placeholder missing from shop purchase payload")
	return string.sub(text, 1, start - 1) .. encodeLocation(p) .. string.sub(text, finish + 1)
end

local function encodeSurface(p: string): string
	local text = HttpService:JSONEncode({
		surface = {
			scopeType = "inExperience",
			universeId = game.GameId,
			placeId = game.PlaceId,
			location = "__SHOP_PURCHASE_LOCATION__",
		},
	})
	local start, finish = string.find(text, pattern, 1, true)
	assert(start ~= nil and finish ~= nil, "location placeholder missing from shop purchase payload")
	return string.sub(text, 1, start - 1) .. p .. string.sub(text, finish + 1)
end

local v = if FFlagEnableNotificationsBuyModalSurface
	then encodeSurface(encodeLocation(nil)) -- inferred equivalent call
	else HttpService:JSONEncode({
		surface = {
			scopeType = "inExperience",
			universeId = game.GameId,
			placeId = game.PlaceId,
			location = { locationType = "personalizedShop" },
		},
	})

local function encodeFreeTrialPayload(value: string) -- 1 equivalent call inferred from this helper
	return encodeSurface(
		"{" .. `"locationType":{HttpService:JSONEncode(value)},`
			.. `"feature":{HttpService:JSONEncode("FreeTrials")}` .. "}"
	)
end

local function getShopPurchasePayload(player, value: string?)
	if FFlagEnableNotificationsBuyModalSurface and value ~= nil then
		return encodeFreeTrialPayload(value) -- inferred equivalent call
	elseif FFlagCategoryLoggingInShopPurchase then
		return encodePayload(player)
	end

	return v
end

return getShopPurchasePayload