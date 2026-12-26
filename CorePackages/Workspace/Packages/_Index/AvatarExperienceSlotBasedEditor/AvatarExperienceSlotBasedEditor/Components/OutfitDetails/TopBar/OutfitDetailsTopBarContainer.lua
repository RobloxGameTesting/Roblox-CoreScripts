local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local React = require(parent.React)

local OutfitDetailsTopBar = require(script.Parent.OutfitDetailsTopBar)
local useOutfitDetailsTopBarProps = require(script.Parent.useOutfitDetailsTopBarProps)

local function OutfitDetailsTopBarContainer(p)
	local outfitDetailsTopBarProps = useOutfitDetailsTopBarProps(p)
	return React.createElement(OutfitDetailsTopBar, outfitDetailsTopBarProps)
end

return OutfitDetailsTopBarContainer