local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local useCanUseCustomOutfitNames = require(AvatarWorkshop.Hooks.useCanUseCustomOutfitNames)
local escapeRichText = require(AvatarWorkshop.Utils.escapeRichText)
local DuplicateAvatarDialogView = require(script.Parent.DuplicateAvatarDialogView)

local function useDuplicateAvatarDialogViewModel(data)
	local canUseCustomOutfitNames = useCanUseCustomOutfitNames()
	local localization = useLocalization({
		title = "Feature.Avatar.Label.Title.DuplicateAvatar",

		body = if canUseCustomOutfitNames and data.outfitName ~= ""
			then { "Feature.Avatar.Message.AddAvatarAgain", prevAvatar = escapeRichText(data.outfitName) }
			else "Feature.Avatar.Label.Message.DuplicateAvatar",
		add = "Feature.Avatar.Label.Add",
		cancel = "Feature.Avatar.Action.Cancel",
	})

	return {
		title = localization.title,
		body = localization.body,
		addText = localization.add,
		cancelText = localization.cancel,
		onConfirm = data.onConfirm,
		onCancel = data.onCancel,
	}
end

return useDuplicateAvatarDialogViewModel