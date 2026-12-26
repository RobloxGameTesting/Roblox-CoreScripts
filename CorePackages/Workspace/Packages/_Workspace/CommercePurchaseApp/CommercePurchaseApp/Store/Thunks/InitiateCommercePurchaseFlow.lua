local CommercePurchaseApp = script:FindFirstAncestor("CommercePurchaseApp")

local CommerceService = game:GetService("CommerceService")
local CommercePurchaseFailed = require(CommercePurchaseApp.Store.Actions.CommercePurchaseFailed)
local CommercePurchaseStarted = require(CommercePurchaseApp.Store.Actions.CommercePurchaseStarted)
local CommercePurchaseCheckout = require(CommercePurchaseApp.Store.Actions.CommercePurchaseCheckout)
local CommercePurchaseEnded = require(CommercePurchaseApp.Store.Actions.CommercePurchaseEnded)
local ErrorCodeEnum = require(CommercePurchaseApp.Enums.ErrorCodeEnum)
local FFlagAddCommerceErrors = require(CommercePurchaseApp.Flags.FFlagAddCommerceErrors)

local parent = CommercePurchaseApp.Parent
local ToastRodux = require(parent.ToastRodux)
local ToastType = ToastRodux.Enums.ToastType
local SetCurrentToastMessage = ToastRodux.Actions.SetCurrentToastMessage

local function convertErrorMessageToErrorCode(kind: string)
	if FFlagAddCommerceErrors then
		if kind == "DeviceTypeNotAllowed" or kind == "PurchasePlatformNotSupported" then
			return ErrorCodeEnum.DeviceNotSupported
		elseif kind == "UniverseNotAllowed" or kind == "ProductContentModerated" or kind == "ProductNotFound" then
			return ErrorCodeEnum.NotPurchasable
		elseif kind == "UserNotAllowed" or kind == "AccountCountryNotSupported" or kind == "UserAgeNotAllowed" then
			return ErrorCodeEnum.AccountNotSupported
		end
		return ErrorCodeEnum.Generic
	end

	if kind == "NotPurchasable" then
		return ErrorCodeEnum.NotPurchasable
	end
	return ErrorCodeEnum.Generic
end

local function handleError(result, object, toastTitle)
	local errorMessageToErrorCode = convertErrorMessageToErrorCode(result)
	if errorMessageToErrorCode == ErrorCodeEnum.Generic then
		object:dispatch(SetCurrentToastMessage({
			toastType = ToastType.NetworkingError,
			toastTitle = toastTitle,
		}))
		object:dispatch(CommercePurchaseEnded())
		return
	end

	object:dispatch(CommercePurchaseFailed(errorMessageToErrorCode))
end

local function InitiateCommercePurchaseFlow(p: string, toastTitle: string)
	return function(object)
		object:dispatch(CommercePurchaseStarted(p))
		local success, result = pcall(function()
			return CommerceService:PrepareCommerceProductPurchase(p)
		end)
		if success then
			object:dispatch(CommercePurchaseCheckout(result.CheckoutSessionId))
		else
			handleError(result, object, toastTitle)
		end
	end
end

return InitiateCommercePurchaseFlow