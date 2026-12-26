local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local IAPExperience = require(parent.IAPExperience)
local PurchasePromptLite = require(parent.PurchasePromptLite)
local LuauPolyfill = require(parent.LuauPolyfill)

return { ProductTypeEnum = PurchasePromptLite.Enums.ProductKind }