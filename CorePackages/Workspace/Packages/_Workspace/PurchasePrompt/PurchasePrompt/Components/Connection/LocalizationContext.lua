local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local Roact = require(parent.Roact)

local context = Roact.createContext(nil)

return context