local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local useStatusBarHeight = require(parent.RobloxAppHooks).useStatusBarHeight

local OutfitDetailsTopBar = require(script.Parent.OutfitDetailsTopBar)

local function useOutfitDetailsTopBarProps(props)
	return {
		statusBarHeight = useStatusBarHeight(),

		LayoutOrder = props.LayoutOrder,
		onClose = props.onClose,
	}
end

return useOutfitDetailsTopBarProps