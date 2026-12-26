local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local InventoryPagesData = require(AvatarWorkshop.Constants.InventoryPagesData)
local createPagesNavigator = require(script.Parent.createPagesNavigator)

local function createInventoryPageRoute(key: string, screen)
	local pageData = InventoryPagesData[key]

	assert(pageData ~= nil, `createInventoryPageRoute: no InventoryPagesData entry for screen "{key}"`)

	return {
		[key] = {
			screen = screen,
			params = { pageData = pageData },
		},
	}
end

return createInventoryPageRoute