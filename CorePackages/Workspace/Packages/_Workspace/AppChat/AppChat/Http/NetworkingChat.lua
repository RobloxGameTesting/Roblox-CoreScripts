local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local NetworkingChat = LuaSocialLibrariesDeps.NetworkingChat

local RoduxNetworking = require(script.Parent.RoduxNetworking)

return NetworkingChat.config({ roduxNetworking = RoduxNetworking })