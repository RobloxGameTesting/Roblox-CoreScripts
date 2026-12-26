local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local SignalsReact = require(parent.SignalsReact)

local InventoryPagesData = require(AvatarWorkshop.Constants.InventoryPagesData)
local useInventoryGridViewModel = require(AvatarWorkshop.Components.Inventory.InventoryGrid.useInventoryGridViewModel)
local ItemSlotsLayout = require(AvatarWorkshop.Components.Layouts.ItemSlotsLayout)
local useShowToast = require(AvatarWorkshop.Hooks.useShowToast)
local getAvatarStateStore = require(AvatarWorkshop.Stores.Getters.getAvatarStateStore)
local EmotesPageTypes = require(script.Parent.EmotesPageTypes)

local IconName = Foundation.Enums.IconName
local useLocalization = Localization.Hooks.useLocalization
local useSignalState = SignalsReact.useSignalState

local function useEmotesPageViewModel(p)
	local signalState = useSignalState(getAvatarStateStore)
	local signalState2 = useSignalState(signalState.getEquippedEmotes)
	local state, setState = React.useState(1)
	local showToast = useShowToast()
	local localization = useLocalization({ alreadyAssigned = "Feature.Avatar.EmoteAlreadyAssigned" })
	local alreadyAssigned = localization.alreadyAssigned

	local getAssetCardState = React.useCallback(function(p: number)
		local isSelected = signalState2[state] == p
		return {
			isSelected = isSelected,
			onActivated = function()
				if isSelected then
					signalState.unequipEmote(state)
					return
				end
				for _, state2 in signalState2 do
					if state2 == p then
						showToast({ title = alreadyAssigned, testId = "avatar-workshop-emote-already-assigned-toast" })
						return
					end
				end
				signalState.equipEmote(p, state)
			end,
		}
	end, { signalState, signalState2, state, showToast, alreadyAssigned })

	local grid = useInventoryGridViewModel({ pageData = p.pageData, getAssetCardState = getAssetCardState })

	local slots = React.useMemo(function()
		local result = table.create(8)
		for i = 1, 8 do
			table.insert(result, {
				id = i,
				text = tostring(i),
				slotType = "Asset",
				content = {
					assetId = signalState2[i],
					placeholderIcon = IconName.SquareFaceWavingHand,
				},
			})
		end
		return result
	end, { signalState2 })

	local onSlotActivated = React.useCallback(function(value)
		if typeof(value) == "number" then
			setState(value)
		end
	end, {})

	return {
		slots = slots,
		activeSlotIds = { [state] = true },
		onSlotActivated = onSlotActivated,
		grid = grid,
	}
end

return useEmotesPageViewModel