local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local addRawValueMethodToEnum = require(parent2.Utility.addRawValueMethodToEnum)
local enumerate = require(parent3.enumerate)

local options = {
	None = "None",
	Loading = "Loading",
	PurchasingItem = "PurchasingItem",
	PurchasingRobux = "PurchasingRobux",
	WaitingForPurchase = "WaitingForPurchase",
	WaitingForRobux = "WaitingForRobux",
}

local result = enumerate(script.Name, options)

addRawValueMethodToEnum(result, options)

return result