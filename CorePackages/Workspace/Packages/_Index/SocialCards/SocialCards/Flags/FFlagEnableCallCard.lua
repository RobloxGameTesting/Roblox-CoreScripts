local SocialCards = script:FindFirstAncestor("SocialCards")
local parent = SocialCards.Parent

local FFlagFriendsCallingClientGate_DEV = require(parent.SharedFlags).FFlagFriendsCallingClientGate_DEV

return game:DefineFastFlag("EnableCallCard2", false) and FFlagFriendsCallingClientGate_DEV