local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local RoduxPresence = LuaSocialLibrariesDeps.RoduxPresence

return RoduxPresence.config({ keyPath = "ChatAppReducer.Presence" })