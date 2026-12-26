local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)

local makeActionCreator = require(script.Parent.makeActionCreator)

return makeActionCreator(script.Name, "robloxSubscriptionProducts")