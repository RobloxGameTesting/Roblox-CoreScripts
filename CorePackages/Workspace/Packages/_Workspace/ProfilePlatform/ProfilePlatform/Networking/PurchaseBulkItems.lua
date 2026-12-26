local HttpService = game:GetService("HttpService")

local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Http = require(parent.Http)
local myRoduxNetworkingImpl = require(ProfilePlatform.Networking.myRoduxNetworkingImpl)

local text = `{Http.Url.APIS_URL}cloud/v2/avatar-marketplace-orders`

local function PurchaseBulkItems(player)
	local postBody = HttpService:JSONEncode({
		purchasingUser = `users/{player.userId}`,
		context = { productSurface = "MARKETPLACE_UA" },
		fulfillmentGroups = {
			{
				strategy = "BEST_EFFORT",
				lineItems = player.lineItems,
			},
		},
	})
	local text2 = `{text}?idempotencyKey.key={HttpService:GenerateGUID(false)}`
	return myRoduxNetworkingImpl(text2, "POST", { postBody = postBody })
end

return PurchaseBulkItems