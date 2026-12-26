local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local createPagesNavigator = require(script.Parent.createPagesNavigator)

local function createPageGroupRoute(key: string, p, p2)
	return {
		[key] = { screen = createPagesNavigator(p, p2) },
	}
end

return createPageGroupRoute