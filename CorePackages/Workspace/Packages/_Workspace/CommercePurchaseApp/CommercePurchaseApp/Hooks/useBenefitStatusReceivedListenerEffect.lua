local CommerceService = game:GetService("CommerceService")

local CommercePurchaseApp = script:FindFirstAncestor("CommercePurchaseApp")
local parent = CommercePurchaseApp.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalization = require(parent.Localization).Hooks.useLocalization

local ToastRodux = require(parent.ToastRodux)
local ToastType = ToastRodux.Enums.ToastType
local SetCurrentToastMessage = ToastRodux.Actions.SetCurrentToastMessage

local function useBenefitStatusReceivedListenerEffect()
	local dispatch = useDispatch()
	local localization = useLocalization({
		granted = "CoreScripts.CommercePurchasePrompt.SuccessToast.Granted",
		pending = "CoreScripts.CommercePurchasePrompt.SuccessToast.GrantPending",
	})
	React.useEffect(function()
		local benefitStatusReceivedConnection
		if dispatch then
			benefitStatusReceivedConnection = CommerceService.BenefitStatusReceived:Connect(function(flag)
				local currentToastMessage
				if flag then
					currentToastMessage = {
						toastType = ToastType.SuccessConfirmation,
						toastTitle = localization.granted,
					}
				else
					currentToastMessage = { toastType = ToastType.NetworkingError, toastTitle = localization.pending }
				end
				dispatch(SetCurrentToastMessage(currentToastMessage))
			end)
		end
		return function()
			if benefitStatusReceivedConnection then
				benefitStatusReceivedConnection:Disconnect()
				benefitStatusReceivedConnection = nil
			end
		end
	end, { dispatch, localization })
end
return useBenefitStatusReceivedListenerEffect