local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local ItemSlotCardBase = require(script.Parent.ItemSlotCardBase)
local AssetSlot = require(script.Parent.AssetSlot)
local BodySlot = require(script.Parent.BodySlot)
local SkinColorSlot = require(script.Parent.SkinColorSlot)

local function ItemSlotCard(props)
	local slotContent
	local transparent = false
	if props.slotType == "Asset" then
		local propsSlotContent = props.slotContent
		slotContent = React.createElement(AssetSlot, {
			assetId = propsSlotContent.assetId,
			placeholderIcon = propsSlotContent.placeholderIcon,
		})
		transparent = propsSlotContent.assetId == nil
	elseif props.slotType == "Body" then
		local propsSlotContent = props.slotContent
		slotContent = React.createElement(BodySlot, {
			head = propsSlotContent.head,
			torso = propsSlotContent.torso,
			rightArm = propsSlotContent.rightArm,
			leftArm = propsSlotContent.leftArm,
			rightLeg = propsSlotContent.rightLeg,
			leftLeg = propsSlotContent.leftLeg,
		})
	elseif props.slotType == "SkinColor" then
		local propsSlotContent = props.slotContent
		slotContent = React.createElement(SkinColorSlot, {
			skinColors = propsSlotContent.skinColors,
		})
	end

	return React.createElement(ItemSlotCardBase, {
		title = props.text,
		selected = props.selected,
		transparent = transparent,
		onActivated = function()
			props.onActivated(props.id)
		end,
		LayoutOrder = props.LayoutOrder,
	}, { SlotContent = slotContent })
end

return ItemSlotCard