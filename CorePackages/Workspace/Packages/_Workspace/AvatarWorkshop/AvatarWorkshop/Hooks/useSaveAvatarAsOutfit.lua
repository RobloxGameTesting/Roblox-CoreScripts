local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local SignalsReact = require(parent.SignalsReact)

local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local createOutfitSaverStore = require(AvatarWorkshop.Stores.Creators.createOutfitSaverStore)
local getOutfitSaverStore = require(AvatarWorkshop.Stores.Getters.getOutfitSaverStore)

local useSignalState = SignalsReact.useSignalState

local function useSaveAvatarAsOutfit()
	local signalState = useSignalState(getOutfitSaverStore)
	local isSaving = useSignalState(signalState.getIsSaving)

	return {
		saveAvatarAsOutfit = signalState.saveAvatarAsOutfit,
		isSaving = isSaving,
	}
end

return useSaveAvatarAsOutfit