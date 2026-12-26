local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local IAPExperience = require(parent.IAPExperience)

local makeActionCreator = require(script.Parent.makeActionCreator)

return makeActionCreator(script.Name, "response")