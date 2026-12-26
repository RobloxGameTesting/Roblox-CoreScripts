local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent
local FFlagEnableBonusJwtInShop = require(parent.SharedFlags).FFlagEnableBonusJwtInShop

return game:DefineFastFlag("RefetchRobuxWidgetAfterPurchase", false) and FFlagEnableBonusJwtInShop