local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local addRawValueMethodToEnum = require(parent3.Utility.addRawValueMethodToEnum)
local enumerate = require(parent4.enumerate)

local options = {
	None = "None",
	PurchaseModal = "PurchaseModal",
	Error = "Error",
	PurchaseVPCModal = "PurchaseVPCModal",
}

local result = enumerate(script.Name, options)

addRawValueMethodToEnum(result, options)

return result