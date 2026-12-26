local CommerceService = game:GetService("CommerceService")

local CommercePurchaseApp = script:FindFirstAncestor("CommercePurchaseApp")
local parent = CommercePurchaseApp.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local CommercePurchasePromptStateEnum = require(CommercePurchaseApp.Enums.CommercePurchasePromptStateEnum)
local selectPromptState = require(CommercePurchaseApp.Store.Selectors.selectPromptState)
local InitiateCommercePurchaseFlow = require(CommercePurchaseApp.Store.Thunks.InitiateCommercePurchaseFlow)
local FFlagAddCommerceErrors = require(CommercePurchaseApp.Flags.FFlagAddCommerceErrors)

local function useCommercePurchaseRequestListenerEffect()
	local dispatch = useDispatch()
	local result = useSelector(selectPromptState)
	local localization = useLocalization({
		genericError = FFlagAddCommerceErrors and "CoreScripts.CommercePurchasePrompt.ErrorPrompt.Body.ErrorLoading"
			or "CoreScripts.CommercePurchasePrompt.ErrorPrompt.GenericError",
	})

	React.useEffect(function()
		local promptCommerceProductPurchaseRequestedConnection
		if dispatch then
			promptCommerceProductPurchaseRequestedConnection = CommerceService.PromptCommerceProductPurchaseRequested:Connect(
				function(p: string)
					if result == CommercePurchasePromptStateEnum.None then
						dispatch(InitiateCommercePurchaseFlow(p, localization.genericError))
					end
				end
			)
		end
		return function()
			if promptCommerceProductPurchaseRequestedConnection then
				promptCommerceProductPurchaseRequestedConnection:Disconnect()
				promptCommerceProductPurchaseRequestedConnection = nil
			end
		end
	end, { dispatch, localization })
end
return useCommercePurchaseRequestListenerEffect