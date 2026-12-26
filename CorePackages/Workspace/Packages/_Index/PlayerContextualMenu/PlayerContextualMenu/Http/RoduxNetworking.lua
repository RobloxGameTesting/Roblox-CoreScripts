local PlayerContextualMenu = script:FindFirstAncestor("PlayerContextualMenu")
local parent = PlayerContextualMenu.Parent
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local RoduxNetworking = LuaSocialLibrariesDeps.RoduxNetworking
local httpRequest = require(script.Parent.httpRequest)

return RoduxNetworking.config({
	keyPath = "EventReceievers.NetworkStatus",
	networkImpl = httpRequest,
})