local CorePackages = game:GetService("CorePackages")
local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator
local parent = script.Parent.Parent
local FFlagAXIaBSinglePurchaseUnifiedEvents = require(parent.Flags.FFlagAXIaBSinglePurchaseUnifiedEvents)

return makeActionCreator(script.Name, function(itemId, itemType, p)
	return {
		itemId = itemId,
		itemType = itemType,
		resalePrice = if FFlagAXIaBSinglePurchaseUnifiedEvents then p else nil,
	}
end)