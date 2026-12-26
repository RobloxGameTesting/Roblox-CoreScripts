local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local Signals = require(parent.Signals)
local useSignalState = require(parent.SignalsReact).useSignalState

local useAvatarEditorStores = require(AvatarExperienceSlotBasedEditor.Context.useAvatarEditorStores)

local signal = Signals.createSignal("")

local function useInventorySearchQuery()
	local inventorySearchStore = useAvatarEditorStores().inventorySearchStore
	return useSignalState(if inventorySearchStore then inventorySearchStore.getQuery else signal)
end

return useInventorySearchQuery