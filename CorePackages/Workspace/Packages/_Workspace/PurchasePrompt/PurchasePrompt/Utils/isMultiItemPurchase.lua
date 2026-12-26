local parent = script.Parent.Parent
local RequestType = require(parent.Enums.RequestType)

function isMultiItemPurchase(player): boolean
	return player == RequestType.Look
end

return isMultiItemPurchase