local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local ArgCheck = require(parent.ArgCheck)

local filterForLinks = require(script.Parent.filterForLinks)

local list = {
	"roblox.com",
	"sitetest%d%.robloxlabs.com",
	"gametest%d%.robloxlabs.com",
	"roblox.cn",
	"roblox.qq.com",
	"roblox%-cn.com",
}

return function(p)
	ArgCheck.isType(p, "table", "filterForLinks.text")

	return filterForLinks(p, list)
end