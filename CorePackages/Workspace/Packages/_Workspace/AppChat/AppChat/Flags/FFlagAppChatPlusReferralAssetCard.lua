local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local FFlagAppChatResolveShareLinkV2 = require(script.Parent.FFlagAppChatResolveShareLinkV2)
local FFlagEnablePlusReferralLandingSheet = require(parent.SharedFlags).FFlagEnablePlusReferralLandingSheet

return game:DefineFastFlag("AppChatPlusReferralAssetCard", false)
	and FFlagAppChatResolveShareLinkV2
	and FFlagEnablePlusReferralLandingSheet