local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent
local Foundation = require(parent.Foundation)
local AXCommon = require(parent.AXCommon)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)

local InventoryItemAvailability = require(script.Parent.Enums.InventoryItemAvailability)
local InventoryItemType = require(script.Parent.Enums.InventoryItemType)
local InventorySearchItemType = require(script.Parent.Enums.InventorySearchItemType)
local InventorySearchSortOption = require(script.Parent.Enums.InventorySearchSortOption)

return {}