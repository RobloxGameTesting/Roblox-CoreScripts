local CorePackages = game:GetService("CorePackages")
local Rodux = require(CorePackages.Packages.Rodux)
local Package = script.Parent.Parent
local SetItemBeingPurchased = require(Package.Actions.SetItemBeingPurchased)
local FFlagAXIaBSinglePurchaseUnifiedEvents = require(Package.Flags.FFlagAXIaBSinglePurchaseUnifiedEvents)

local v = {
	itemType = nil,
	itemId = nil,
	resalePrice = nil,
}

return Rodux.createReducer(v, {
	[SetItemBeingPurchased.name] = function(_, data)
		return {
			itemType = data.itemType,
			itemId = data.itemId,
			resalePrice = if FFlagAXIaBSinglePurchaseUnifiedEvents then data.resalePrice else nil,
		}
	end,
})