local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Localization = require(parent.Localization)
local SignalsReact = require(parent.SignalsReact)

local FFlagAvatarWorkshopPreviewCategoryFocus = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopPreviewCategoryFocus)
local CurrentAvatarPreviewView = require(script.Parent.CurrentAvatarPreviewView)
local InventoryPagesData = require(AvatarWorkshop.Constants.InventoryPagesData)
local getAvatarStateStore = require(AvatarWorkshop.Stores.Getters.getAvatarStateStore)

local useLocalization = Localization.Hooks.useLocalization
local useSignalState = SignalsReact.useSignalState

local function useCurrentAvatarPreviewViewModel(p)
	local signalState = useSignalState(getAvatarStateStore)
	local avatarState = useSignalState(signalState.getAvatarState)
	local loadFailed = useSignalState(signalState.getLoadCurrentAvatarFailed)
	local localization = useLocalization({
		loadAvatarError = "Feature.Avatar.Message.FailedToLoadAvatar",
		tryAgain = "Feature.AvatarWorkshop.Action.TryAgain",
	})

	return {
		avatarState = avatarState,
		pageData = if FFlagAvatarWorkshopPreviewCategoryFocus and p then p.pageData else nil,
		loadFailed = loadFailed,
		loadErrorText = localization.loadAvatarError,
		tryAgainText = localization.tryAgain,
		onTryAgain = signalState.loadCurrentAvatar,
	}
end

return useCurrentAvatarPreviewViewModel