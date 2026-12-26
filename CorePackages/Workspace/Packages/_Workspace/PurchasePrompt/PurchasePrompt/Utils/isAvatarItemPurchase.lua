local parent = script.Parent.Parent
local RequestType = require(parent.Enums.RequestType)

local set = {
	[RequestType.Asset] = true,
	[RequestType.Bundle] = true,
	[RequestType.Look] = true,

	[RequestType.RobuxUpsell] = true,
}

local function isAvatarItemPurchase(key): boolean
	return set[key] == true
end

return isAvatarItemPurchase