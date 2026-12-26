local CommerceService = game:GetService("CommerceService")

local CommercePurchaseApp = script:FindFirstAncestor("CommercePurchaseApp")
local parent = CommercePurchaseApp.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local CommercePurchasePromptStateEnum = require(CommercePurchaseApp.Enums.CommercePurchasePromptStateEnum)
local selectPromptState = require(CommercePurchaseApp.Store.Selectors.selectPromptState)
local selectCommerceProductId = require(CommercePurchaseApp.Store.Selectors.selectCommerceProductId)
local selectCheckoutSessionId = require(CommercePurchaseApp.Store.Selectors.selectCheckoutSessionId)

local CommercePurchaseEnded = require(CommercePurchaseApp.Store.Actions.CommercePurchaseEnded)

local function usePurchaseBrowserClosedListenerEffect()
	local dispatch = useDispatch()
	local result = useSelector(selectPromptState)
	local result2 = useSelector(selectCommerceProductId)
	local result3 = useSelector(selectCheckoutSessionId)
	React.useEffect(function()
		local purchaseBrowserClosedConnection
		if dispatch then
			purchaseBrowserClosedConnection = CommerceService.PurchaseBrowserClosed:Connect(function()
				if result == CommercePurchasePromptStateEnum.Checkout then
					CommerceService:SignalPromptCommerceProductPurchaseFinished(
						result2,
						true,
						result3
					)
					dispatch(CommercePurchaseEnded())
				end
			end)
		end
		return function()
			if purchaseBrowserClosedConnection then
				purchaseBrowserClosedConnection:Disconnect()
				purchaseBrowserClosedConnection = nil
			end
		end
	end, { dispatch, result, result2, result3 })
end
return usePurchaseBrowserClosedListenerEffect