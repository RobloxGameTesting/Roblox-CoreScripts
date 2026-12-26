local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local ButtonVariant = Foundation.Enums.ButtonVariant
local useLocalization = require(parent.Localization).Hooks.useLocalization

local function EditProfileModal(props)
	local localization = useLocalization({
		title = props.titleKey,
		saveButtonText = props.saveKey,
	})
	return React.createElement(Dialog.Root, { onClose = props.onClose }, {
		Title = React.createElement(Dialog.Title, {
			text = localization.title,
			LayoutOrder = 1,
		}),
		Content = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			props.component
		),
		Actions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = localization.saveButtonText,
					variant = ButtonVariant.Emphasis,
					isLoading = props.isLoading,
					isDisabled = props.isDisabled,
					onActivated = props.onSave,
				},
			},
		}),
	})
end

return EditProfileModal