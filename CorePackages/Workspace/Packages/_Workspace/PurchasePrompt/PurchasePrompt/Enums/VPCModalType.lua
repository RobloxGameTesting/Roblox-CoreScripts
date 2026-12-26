local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local enumerate = PurchasePromptDeps.enumerate

local addRawValueMethodToEnum = require(PurchasePrompt.Utils.addRawValueMethodToEnum)

local options = {
	None = "None",
	EnablePurchase = "EnablePurchase",
}

local enumerate2 = enumerate(script.Name, options)

addRawValueMethodToEnum(enumerate2, options)

return enumerate2