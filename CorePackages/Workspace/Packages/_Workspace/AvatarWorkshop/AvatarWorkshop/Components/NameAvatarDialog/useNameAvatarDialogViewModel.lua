local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Localization = require(parent.Localization)
local React = require(parent.React)
local useLocalization = Localization.Hooks.useLocalization

local isOutfitNameValid = require(AvatarWorkshop.Utils.isOutfitNameValid)
local NameAvatarDialogView = require(script.Parent.NameAvatarDialogView)

local function validateName(text: string) -- 2 equivalent calls inferred from this helper
	local v = if string.find(text, "%S") then string.match(text, "^%s*(.*%S)") else ""
	local flag = text ~= "" and not isOutfitNameValid(v)
	return v, flag, text ~= "" and not flag
end

local function useNameAvatarDialogViewModel(data)
	local localization = useLocalization({
		title = "Feature.Avatar.Title.NameAvatarOutfit",
		add = "Feature.Avatar.Label.Add",
		cancel = "CommonUI.Controls.Action.Cancel",
		invalidName = "Feature.Avatar.Message.InvalidName",
		defaultAvatarName = "Feature.AvatarWorkshop.Label.DefaultAvatarName",
	})

	local name, setName = React.useState(data.defaultName or localization.defaultAvatarName)

	local ref = React.useRef(name)
	local _, hasNameError, canConfirm = validateName(name) -- inferred equivalent call
	local onNameChanged = React.useCallback(function(current: string)
		ref.current = current
		setName(current)
	end, {})

	local onConfirm = data.onConfirm
	local onConfirm2 = React.useCallback(function()
		local v, _, v2 = validateName(ref.current) -- inferred equivalent call
		if v2 then
			onConfirm(v)
		end
	end, { onConfirm })

	return {
		title = localization.title,
		addText = localization.add,
		cancelText = localization.cancel,
		name = name,
		hasNameError = hasNameError,
		nameHint = if hasNameError then localization.invalidName else nil,
		canConfirm = canConfirm,
		onNameChanged = onNameChanged,
		onConfirm = onConfirm2,
		onCancel = data.onCancel,
	}
end

return useNameAvatarDialogViewModel