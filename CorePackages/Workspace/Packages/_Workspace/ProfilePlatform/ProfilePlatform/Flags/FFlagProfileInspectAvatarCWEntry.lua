local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local FFlagSocialEnableProfileInspectAndBuy = require(parent.SharedFlags).FFlagSocialEnableProfileInspectAndBuy

return game:DefineFastFlag("ProfileInspectAvatarCWEntry_v2", false) and FFlagSocialEnableProfileInspectAndBuy