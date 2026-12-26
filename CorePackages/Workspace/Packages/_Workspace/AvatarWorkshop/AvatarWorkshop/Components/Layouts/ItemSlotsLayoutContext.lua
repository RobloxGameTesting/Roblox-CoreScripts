local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local v = {
	contentInsetTop = 0,
	isRowHidden = false,
	onContentScrolled = function() end,
	showRow = function() end,
}

return React.createContext(v)