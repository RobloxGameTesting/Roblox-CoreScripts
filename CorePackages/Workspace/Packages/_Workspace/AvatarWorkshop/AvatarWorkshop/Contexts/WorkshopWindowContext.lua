local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local v = {
	verticalLayout = false,
	onClose = function() end,
	respawnEnabled = false,
	respawn = function() end,
}

return React.createContext(v)