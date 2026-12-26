local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation

local OutfitDetailsActionBar = require(script.Parent.OutfitDetailsActionBar)
local avatarScreen = require(parent.AvatarExperienceNavigation).Enums.AvatarScreen

local function useOutfitDetailsActionBarProps(props)
	local navigation = useNavigation()
	local outfitId = props.outfitId

	local localization = useLocalization({
		rename = "Feature.Avatar.Action.Rename",
		delete = "Feature.Avatar.Action.Delete",
	})

	local onRenameOutfit = React.useCallback(function()
		navigation.navigate(avatarScreen.RenameOutfitDialog, { outfitId = outfitId })
	end, { navigation, outfitId })

	local onDeleteOutfit = React.useCallback(function()
		navigation.navigate(avatarScreen.DeleteOutfitDialog, {
			outfitIds = { outfitId },
		})
	end, { navigation, outfitId })

	return {
		renameText = localization.rename,
		deleteText = localization.delete,
		onRenameOutfit = onRenameOutfit,
		onDeleteOutfit = onDeleteOutfit,
		LayoutOrder = props.LayoutOrder,
	}
end

return useOutfitDetailsActionBarProps