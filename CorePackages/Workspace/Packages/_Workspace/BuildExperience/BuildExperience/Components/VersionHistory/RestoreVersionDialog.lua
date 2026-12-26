local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildExperienceUpdateVerbiage = require(BuildExperience.Flags.FFlagBuildExperienceUpdateVerbiage)

local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize

local ButtonVariant = Foundation.Enums.ButtonVariant
local FFlagEnableTeamTestLua = SharedFlags.FFlagEnableTeamTestLua

local function RestoreVersionDialog(props)
	local localization = useLocalization({
		cancel = LocalizationStrings.VERSION_HISTORY_CANCEL,
		continue = LocalizationStrings.VERSION_HISTORY_CONTINUE,
		revert = LocalizationStrings.CHAT_REVERT_CONFIRMATION_ACTION,
		restore = LocalizationStrings.VERSION_HISTORY_RESTORE,
	})
	local cancel = localization.cancel
	local continue = localization.continue
	local revert = localization.revert
	local restore = localization.restore
	local onActivated = React.useCallback(function()
		if props.isLoading then
			return
		end
		props.onRestore()
	end, { props.isLoading, props.onRestore })
	local onActivated2 = React.useCallback(function()
		if props.isLoading then
			return
		end
		props.onCancel()
	end, { props.isLoading, props.onCancel })

	local props2 = React.useMemo(function()
		return {
			LayoutOrder = 3,
			actions = {
				{
					text = if FFlagBuildExperienceUpdateVerbiage then continue
						elseif FFlagEnableTeamTestLua then revert
						else restore,

					variant = ButtonVariant.Emphasis,
					isDisabled = props.isLoading,
					isLoading = props.isLoading,
					onActivated = onActivated,
				},
				{
					text = cancel,
					variant = ButtonVariant.Standard,
					isDisabled = props.isLoading,
					onActivated = onActivated2,
				},
			},
		}
	end, { cancel, onActivated, onActivated2, props.isLoading, continue, restore, revert })

	if props.isOpen == false then
		return nil
	end

	return React.createElement(Dialog.Root, {
		disablePortal = false,
		hasBackdrop = true,
		size = DialogSize.Small,
		testId = "restore-version-dialog",
	}, {
		Title = React.createElement(Dialog.Title, {
			LayoutOrder = 1,
			text = props.title,
		}),
		Content = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				Description = React.createElement(Dialog.Text, { Text = props.description }),
			}
		),
		Actions = React.createElement(Dialog.Actions, props2),
	})
end

return RestoreVersionDialog