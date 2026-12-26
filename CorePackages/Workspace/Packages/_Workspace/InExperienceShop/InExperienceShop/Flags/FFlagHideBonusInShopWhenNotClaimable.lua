local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent
local FFlagEnableInExperienceShop = require(parent.SharedFlags).FFlagEnableInExperienceShop

return game:DefineFastFlag("HideBonusInShopWhenNotClaimable", false) and FFlagEnableInExperienceShop