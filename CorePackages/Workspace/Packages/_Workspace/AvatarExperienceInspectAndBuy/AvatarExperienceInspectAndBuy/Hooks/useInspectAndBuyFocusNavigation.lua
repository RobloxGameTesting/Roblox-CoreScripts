local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local FocusNavigationUtils = require(parent.FocusNavigationUtils)

local Types = require(AvatarExperienceInspectAndBuy.Types)

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigableSurfaceRegistry = FocusNavigationUtils.FocusNavigableSurfaceRegistry
local useRegisterFocusNavigableSurface = FocusNavigableSurfaceRegistry.useRegisterFocusNavigableSurface
local useDeRegisterFocusNavigableSurface = FocusNavigableSurfaceRegistry.useDeRegisterFocusNavigableSurface
local useRegistryEntry = FocusNavigableSurfaceRegistry.useRegistryEntry
local useAutoFocus = FocusNavigationUtils.useAutoFocus
local useDescendantHasFocus = FocusNavigationUtils.useDescendantHasFocus
local useLastInputMode = FocusNavigationUtils.useLastInputMode

local function selectItemBeingPurchased(p)
	return p.itemBeingPurchased
end

local function useInspectAndBuyFocusNavigation()
	local focusRef, setFocusRef = React.useState(nil)
	local state, setState = React.useState(false)

	local result = useSelector(selectItemBeingPurchased)
	local hasItemId = result and result.itemId ~= nil

	local registerFocusNavigableSurface = useRegisterFocusNavigableSurface()
	local deRegisterFocusNavigableSurface = useDeRegisterFocusNavigableSurface()
	local autoFocus = useAutoFocus({ focusRef }, 0.1)
	local descendantHasFocus = useDescendantHasFocus(focusRef)
	local lastInputMode = useLastInputMode()
	local isFocus = lastInputMode == "Focus"

	local v = hasItemId or state

	local hasRegistryEntry = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.PopUp) ~= nil
	local hasRegistryEntry2 = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.ContextualMenu) ~= nil
	local hasRegistryEntry3 = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.ModerationOverlay) ~= nil
	local v2 = hasRegistryEntry or hasRegistryEntry2 or hasRegistryEntry3

	React.useEffect(function()
		local promptBulkPurchaseRequestedConnection = MarketplaceService.PromptBulkPurchaseRequested:Connect(function(player)
			if player == Players.LocalPlayer then
				setState(true)
			end
		end)
		local promptBulkPurchaseFinishedConnection = MarketplaceService.PromptBulkPurchaseFinished:Connect(function(player)
			if player == Players.LocalPlayer then
				setState(false)
			end
		end)

		return function()
			promptBulkPurchaseRequestedConnection:Disconnect()
			promptBulkPurchaseFinishedConnection:Disconnect()
		end
	end, {})

	React.useEffect(function()
		if v then
			deRegisterFocusNavigableSurface(FocusNavigableSurfaceIdentifierEnum.CentralOverlay, focusRef)
			GuiService:RemoveSelectionGroup("InspectAndBuyApp")
			return function() end
		end

		if focusRef then
			registerFocusNavigableSurface(FocusNavigableSurfaceIdentifierEnum.CentralOverlay, focusRef)
			GuiService:AddSelectionParent("InspectAndBuyApp", focusRef)
		else
			deRegisterFocusNavigableSurface(FocusNavigableSurfaceIdentifierEnum.CentralOverlay, focusRef)
			GuiService:RemoveSelectionGroup("InspectAndBuyApp")
			GuiService.SelectedCoreObject = nil
		end

		return function()
			deRegisterFocusNavigableSurface(FocusNavigableSurfaceIdentifierEnum.CentralOverlay, focusRef)
			GuiService:RemoveSelectionGroup("InspectAndBuyApp")
			GuiService.SelectedCoreObject = nil
		end
	end, { focusRef, v, deRegisterFocusNavigableSurface, registerFocusNavigableSurface })

	local v3 = isFocus and focusRef and not descendantHasFocus and not v and not v2

	React.useEffect(function()
		local result
		if v3 then
			result = autoFocus()
		end
		return function()
			if result then
				result.cancel()
			end
		end
	end, { v3, autoFocus })

	return {
		setFocusRef = setFocusRef,
		focusNavigationProps = {
			SelectionGroup = true,
			SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
			SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
			SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
			SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
		},
	}
end

return useInspectAndBuyFocusNavigation