local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent
local Signals = require(parent.Signals)
local createShopGlobalIconStore = require(script.createShopGlobalIconStore)

return Signals.createComputed(createShopGlobalIconStore)