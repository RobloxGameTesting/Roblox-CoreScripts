local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent
local React = require(parent.React)

local InventorySearchTopBarView = require(script.Parent.InventorySearchTopBarView)
local useInventorySearchTopBarViewModel = require(script.Parent.useInventorySearchTopBarViewModel)

local function InventorySearchTopBarContainer()
	local inventorySearchTopBarViewModel = useInventorySearchTopBarViewModel()
	return React.createElement(InventorySearchTopBarView, inventorySearchTopBarViewModel)
end

return InventorySearchTopBarContainer