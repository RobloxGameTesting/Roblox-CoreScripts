local TransientUIOverlay = script:FindFirstAncestor("TransientUIOverlay")
local parent = TransientUIOverlay.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ButtonVariant = Foundation.Enums.ButtonVariant
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local FoundationProvider = Foundation.FoundationProvider
local Orientation = Foundation.Enums.Orientation
local usePreferences = Foundation.Hooks.usePreferences

local Types = require(TransientUIOverlay.Types)

local GetTransientUIOverlayStore = require(TransientUIOverlay.Stores.GetTransientUIOverlayStore)

local function TransientDialog(props)
	local preferences = usePreferences()

	local actions = {}
	local primaryActionText = props.primaryActionText
	local onPrimaryActivated = props.onPrimaryActivated
	if primaryActionText ~= nil and onPrimaryActivated ~= nil then
		table.insert(actions, {
			text = primaryActionText,
			variant = ButtonVariant.Emphasis,
			onActivated = function()
				GetTransientUIOverlayStore(false).clearDialog()
				onPrimaryActivated()
			end,
		})
	end
	table.insert(actions, {
		text = props.secondaryActionText,
		variant = ButtonVariant.Standard,
		onActivated = function()
			GetTransientUIOverlayStore(false).clearDialog()
			props.onSecondaryActivated()
		end,
	})

	local dialog = React.createElement(Dialog.Root, {
		disablePortal = false,
		hasBackdrop = true,
		onClose = if props.onClose ~= nil
			then function()
				GetTransientUIOverlayStore(false).clearDialog()
				props.onClose()
			end
			else nil,

		size = DialogSize.Small,
		testId = "transient-ui-dialog",
	}, {
		Title = React.createElement(Dialog.Title, {
			text = props.title,
			LayoutOrder = 1,
		}),
		Content = if props.body ~= nil
			then React.createElement(
				Dialog.Content,
				{ LayoutOrder = 2 },
				{
					Body = React.createElement(Dialog.Text, {
						Text = props.body,
						LayoutOrder = 1,
					}),
				}
			)
			else nil,

		Actions = React.createElement(Dialog.Actions, {
			orientation = Orientation.Horizontal,
			LayoutOrder = 3,
			actions = actions,
		}),
	})

	if props.colorMode ~= nil then
		return (React.createElement("Folder", nil, {
			Provider = React.createElement(FoundationProvider, {
				colorMode = props.colorMode,
				device = props.device,
				preferences = {
					preferredTextSize = preferences.preferredTextSize,
					preferredTransparency = preferences.preferredTransparency,
					reducedMotion = preferences.reducedMotion,
				},
			}, { Dialog = dialog }),
		}))
	end
	return dialog
end

return TransientDialog