local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local React = require(parent.React)

local OutfitDetailsActionBar = require(script.Parent.OutfitDetailsActionBar)
local useOutfitDetailsActionBarProps = require(script.Parent.useOutfitDetailsActionBarProps)

local function OutfitDetailsActionBarContainer(p)
	local outfitDetailsActionBarProps = useOutfitDetailsActionBarProps(p)
	return React.createElement(OutfitDetailsActionBar, outfitDetailsActionBarProps)
end

return OutfitDetailsActionBarContainer