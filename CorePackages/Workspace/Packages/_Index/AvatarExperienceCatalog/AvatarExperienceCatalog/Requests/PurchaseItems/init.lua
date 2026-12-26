local HttpService = game:GetService("HttpService")

local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local Http = require(parent.Http)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMISEnableMultiShoppingUnifiedEvents = AvatarExperienceFlags.FFlagAXMISEnableMultiShoppingUnifiedEvents

local APIS_URL = Http.Url.APIS_URL
local text = `{APIS_URL}cloud/v2/avatar-marketplace-orders`

local function purchaseItems(data)
	local lookIds = {}
	if FFlagAXMISEnableMultiShoppingUnifiedEvents then
		if data.lookId then
			table.insert(lookIds, data.lookId)
		end
		if data.makeupLookId then
			table.insert(lookIds, data.makeupLookId)
		end
	end

	local postBody = HttpService:JSONEncode({
		purchasingUser = `users/{data.userId}`,
		context = {
			productSurface = "MARKETPLACE_UA",
			lookId = data.lookId,
			lookContext = if FFlagAXMISEnableMultiShoppingUnifiedEvents then { lookIds = lookIds } else nil,
		},

		fulfillmentGroups = {
			{
				strategy = "BEST_EFFORT",
				lineItems = data.lineItems,
			},
		},
	})
	local text2 = `{text}?idempotencyKey.key={HttpService:GenerateGUID(false)}`
	return data.networkImpl(text2, "POST", { postBody = postBody })
end

return purchaseItems