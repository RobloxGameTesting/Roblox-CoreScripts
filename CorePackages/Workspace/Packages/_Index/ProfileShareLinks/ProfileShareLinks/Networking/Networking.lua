local ProfileShareLinks = script:FindFirstAncestor("ProfileShareLinks")
local parent = ProfileShareLinks.Parent
local ShareLinksNetworking = require(parent.ShareLinksNetworking)

local configuredRoduxNetworking = require(script.Parent.configuredRoduxNetworking)

return {
	ShareLinksNetworking = ShareLinksNetworking.config({
		roduxNetworking = configuredRoduxNetworking,
	}),
}