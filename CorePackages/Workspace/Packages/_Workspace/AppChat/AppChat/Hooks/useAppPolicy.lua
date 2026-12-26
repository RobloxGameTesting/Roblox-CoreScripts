local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local UniversalAppPolicy = require(parent.UniversalAppPolicy)
return UniversalAppPolicy.useAppPolicy