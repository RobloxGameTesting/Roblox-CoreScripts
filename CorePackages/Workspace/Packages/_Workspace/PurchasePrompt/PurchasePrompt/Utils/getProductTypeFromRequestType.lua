local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local RequestType = require(PurchasePrompt.Enums.RequestType)
local types = require(PurchasePrompt.types)
local ProductTypeEnum = types.ProductTypeEnum

local dict = {
	[RequestType.Asset] = ProductTypeEnum.Asset,
	[RequestType.Bundle] = ProductTypeEnum.Bundle,
	[RequestType.GamePass] = ProductTypeEnum.Gamepass,
	[RequestType.Product] = ProductTypeEnum.Product,
	[RequestType.AvatarCreationFee] = ProductTypeEnum.AvatarCreationFee,
	[RequestType.Experience] = ProductTypeEnum.Experience,
	[RequestType.Look] = ProductTypeEnum.Look,
	[RequestType.DeveloperSubscription] = ProductTypeEnum.DeveloperSubscription,
	[RequestType.VIPServer] = ProductTypeEnum.VIPServer,
}

function getProductTypeFromRequestType(key)
	return dict[key] or ProductTypeEnum.Unknown
end

return getProductTypeFromRequestType