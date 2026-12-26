local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState
local useLocalization = Localization.Hooks.useLocalization

local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local createOutfitSaverStore = require(AvatarWorkshop.Stores.Creators.createOutfitSaverStore)
local createSaveAvatarFlowStore = require(AvatarWorkshop.Stores.Creators.createSaveAvatarFlowStore)
local getSaveAvatarFlowStore = require(AvatarWorkshop.Stores.Getters.getSaveAvatarFlowStore)
local useCanUseCustomOutfitNames = require(AvatarWorkshop.Hooks.useCanUseCustomOutfitNames)
local useDismissToast = require(AvatarWorkshop.Hooks.useDismissToast)
local useShowToast = require(AvatarWorkshop.Hooks.useShowToast)
local SaveAvatarFlowStepEnum = require(AvatarWorkshop.Enums.SaveAvatarFlowStepEnum)
local SaveAvatarFlowView = require(script.Parent.SaveAvatarFlowView)

local ButtonVariant = Foundation.Enums.ButtonVariant

local bySignalState = {
	OutfitLimitReached = "Feature.Avatar.Message.ReachedMaxOutfits",
	InvalidName = "Feature.Avatar.Message.InvalidName",
	PermissionDenied = "Feature.Avatar.Message.UnknownErrorCreatingOutfit",
	SaveInProgress = "Feature.Avatar.Message.UnknownErrorCreatingOutfit",
	Other = "Feature.Avatar.Message.UnknownErrorCreatingOutfit",
}

local function useSaveAvatarFlowViewModel()
	local signalState = useSignalState(getSaveAvatarFlowStore)

	local step = useSignalState(signalState.getStep)
	local duplicateOutfitName = useSignalState(signalState.getDuplicateOutfitName)
	local defaultName = useSignalState(signalState.getDefaultName)
	local signalState2 = useSignalState(signalState.getSaveFailure)
	local signalState3 = useSignalState(signalState.getCanRetry)
	local signalState4 = useSignalState(signalState.getAddedAvatar)
	local canUseCustomOutfitNames = useCanUseCustomOutfitNames()

	React.useEffect(function()
		return function()
			signalState.cancel()
			signalState.dismissAddedAvatar()
		end
	end, { signalState })

	local localization = useLocalization({
		message =
			if signalState2 then bySignalState[signalState2] else "Feature.Avatar.Message.UnknownErrorCreatingOutfit",
		tryAgain = "Feature.AvatarWorkshop.Action.TryAgain",
	})
	local showToast = useShowToast()
	local dismissToast = useDismissToast()
	local retry = if signalState3 then signalState.retry else nil
	local cancel = signalState.cancel
	local dismissFailure = signalState.dismissFailure

	local message = if step == SaveAvatarFlowStepEnum.SaveFailed and signalState2 then localization.message else nil

	local tryAgain = localization.tryAgain
	React.useEffect(function()
		if message == nil then
			return function() end
		end
		local actions
		if retry then
			actions = {
				{
					text = tryAgain,
					variant = ButtonVariant.Emphasis,
					onActivated = retry,
				},
			}
		end
		local result = showToast({
			title = message,
			actions = actions,
			onDismiss = dismissFailure,
			testId = "avatar-workshop-save-avatar-failed-toast",
		})
		return function()
			dismissToast(result)
		end
	end, { showToast, dismissToast, message, tryAgain, retry, dismissFailure })

	local dismissAddedAvatar = signalState.dismissAddedAvatar
	local name = if signalState4 then signalState4.name else ""
	local localization2 = useLocalization({ name = "CommonUI.Features.Label.Avatar" })
	local avatarName = if name == "" then localization2.name else name
	local localization3 = useLocalization({
		text = { "Feature.AvatarWorkshop.Message.AvatarAdded", avatarName = avatarName },
	})
	local text = localization3.text

	React.useEffect(function()
		if signalState4 == nil then
			return
		end
		showToast({ title = text, testId = "avatar-workshop-avatar-added-toast" })
		dismissAddedAvatar()
	end, { showToast, dismissAddedAvatar, signalState4, text })

	local confirmAvatar = signalState.confirmAvatar
	local onConfirmAvatar = React.useCallback(function(p)
		confirmAvatar(p, canUseCustomOutfitNames)
	end, { confirmAvatar, canUseCustomOutfitNames })

	return {
		step = step,
		duplicateOutfitName = duplicateOutfitName or "",
		defaultName = defaultName,
		onConfirmDuplicate = signalState.confirmDuplicate,
		onConfirmAvatar = onConfirmAvatar,
		onConfirmName = signalState.confirmName,
		onCancel = cancel,
	}
end

return useSaveAvatarFlowViewModel