local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Localization = require(parent.Localization)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = Localization.Hooks.useLocalization
local useSignalState = SignalsReact.useSignalState

local useAvatarPreviewViewModel = require(AvatarWorkshop.Components.AvatarPreview.useAvatarPreviewViewModel)
local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local getAvatarStateStore = require(AvatarWorkshop.Stores.Getters.getAvatarStateStore)
local AddAvatarDialogView = require(script.Parent.AddAvatarDialogView)

local function useAddAvatarDialogViewModel(p)
	local localization = useLocalization({
		title = "Feature.AvatarWorkshop.Heading.AddAvatar",
		body = "Feature.AvatarWorkshop.Description.AddAvatar",
		add = "Feature.Avatar.Label.Add",
		cancel = "Feature.Avatar.Action.Cancel",
		previewFailed = "Feature.Avatar.Message.FailedToLoadAvatar",
		tryAgain = "Feature.AvatarWorkshop.Action.TryAgain",
	})
	local signalState = useSignalState(getAvatarStateStore)
	local avatarState = useSignalState(signalState.getAvatarState)
	local signalState2 = useSignalState(signalState.getLoadCurrentAvatarFailed)

	local state, setState = React.useState(nil)

	local onBuildFailed = React.useCallback(function(p)
		setState(p)
	end, {})

	local onRetryPreview = React.useCallback(function()
		setState(nil)
	end, {})

	local previewProps = React.useMemo(function()
		if avatarState == nil then
			return nil
		end
		return {
			avatarState = avatarState,
			onBuildFailed = onBuildFailed,
		}
	end, { avatarState, onBuildFailed })

	local onConfirm = p.onConfirm
	local onConfirm2 = React.useCallback(function()
		if avatarState then
			onConfirm(avatarState)
		end
	end, { avatarState, onConfirm })

	return {
		previewProps = previewProps,
		hasLoadFailed = avatarState == nil and signalState2,
		onRetryLoad = signalState.loadCurrentAvatar,
		hasPreviewFailed = avatarState ~= nil and state == avatarState,
		onRetryPreview = onRetryPreview,
		onConfirm = onConfirm2,
		onCancel = p.onCancel,
		titleText = localization.title,
		bodyText = localization.body,
		addText = localization.add,
		cancelText = localization.cancel,
		previewFailedText = localization.previewFailed,
		tryAgainText = localization.tryAgain,
	}
end

return useAddAvatarDialogViewModel