local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local SharedFlags = require(parent.SharedFlags)
local FFlagAllowAmpV2FeatureAccessCall = SharedFlags.FFlagAllowAmpV2FeatureAccessCall

return FFlagAllowAmpV2FeatureAccessCall and game:DefineFastFlag("ExpChatRefactorEnabledMessageLogic", false)