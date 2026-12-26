local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarInventory = require(parent.DataHydration.AvatarInventory)
local SignalsReact = require(parent.SignalsReact)

local FFlagAXAvatarWorkshopPinning = require(AvatarWorkshop.Flags.FFlagAXAvatarWorkshopPinning)
local getWornOutfitStore = require(AvatarWorkshop.Stores.Getters.getWornOutfitStore)

local useSignalState = SignalsReact.useSignalState

local function useWornOutfit(p: string?)
	local signalState = useSignalState(getWornOutfitStore)
	local signalState2 = useSignalState(signalState.getWornOutfit)
	local signalState3 = if FFlagAXAvatarWorkshopPinning then useSignalState(signalState.getWornOutfits) else nil

	if FFlagAXAvatarWorkshopPinning and p and signalState3 then
		for _, state in signalState3 do
			if tostring(state.itemId) == p then
				return state
			end
		end
	end
	return signalState2
end

return useWornOutfit