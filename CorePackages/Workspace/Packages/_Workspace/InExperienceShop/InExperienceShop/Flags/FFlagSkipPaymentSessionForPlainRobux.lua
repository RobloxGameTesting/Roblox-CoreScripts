local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent
local SharedFlags = require(parent.SharedFlags)
local FFlagEnableInExperienceShop = SharedFlags.FFlagEnableInExperienceShop

return game:DefineFastFlag("SkipPaymentSessionForPlainRobux", false) and FFlagEnableInExperienceShop