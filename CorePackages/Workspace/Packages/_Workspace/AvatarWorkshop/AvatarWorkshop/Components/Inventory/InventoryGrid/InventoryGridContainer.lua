local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local InventoryPagesData = require(AvatarWorkshop.Constants.InventoryPagesData)
local useNavigation = require(AvatarWorkshop.Hooks.useNavigation)
local InventoryGridTypes = require(script.Parent.InventoryGridTypes)
local InventoryGridView = require(script.Parent.InventoryGridView)
local useInventoryGridViewModel = require(script.Parent.useInventoryGridViewModel)

local function InventoryGridContainer(_)
	local navigation = useNavigation()
	local param = navigation.getParam("pageData")

	local inventoryGridViewModel = useInventoryGridViewModel({ pageData = param })
	return React.createElement(InventoryGridView, inventoryGridViewModel)
end

return InventoryGridContainer