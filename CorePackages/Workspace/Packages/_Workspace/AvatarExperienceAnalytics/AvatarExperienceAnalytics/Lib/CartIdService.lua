local HttpService = game:GetService("HttpService")

local guid = HttpService:GenerateGUID(false)

local function getCartId()
	return guid
end

local function refreshCartId()
	guid = HttpService:GenerateGUID(false)
end

return {
	getCartId = getCartId,
	refreshCartId = refreshCartId,
}