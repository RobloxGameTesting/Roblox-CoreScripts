local HttpService = game:GetService("HttpService")
local getLocalizedToastStringFromHttpError = require(script.Parent.getLocalizedToastStringFromHttpError)

local parent = script:FindFirstAncestor("RobloxAppToastsRodux").Parent
local mutedError = require(parent.Loggers).mutedError
local ToastRodux = require(parent.ToastRodux)
local ToastType = ToastRodux.Enums.ToastType
local SetCurrentToastMessage = ToastRodux.Actions.SetCurrentToastMessage
local tutils = require(parent.tutils)

local defineFastFlag = game:DefineFastFlag("LuaAppMutedSetNetworkingErrorToast", false)

local function getUserFacingMessage(options)
	local success, result = pcall(HttpService.JSONDecode, HttpService, options.Body)
	if not success then
		return nil
	end

	local errors = result.errors
	if errors then
		for _, err in ipairs(errors) do
			local userFacingMessage = err.userFacingMessage
			if userFacingMessage ~= nil then
				return userFacingMessage
			end
		end
	elseif defineFastFlag then
		mutedError("No errors given in err.Body, err = " .. tutils.toString(options))
	end

	return nil
end

return function(options)
	options = options or {}
	assert(options, "not nil")

	return function(object)
		local userFacingMessage = getUserFacingMessage(options)
		if userFacingMessage then
			object:dispatch(SetCurrentToastMessage({
				toastType = ToastType.InformationMessage,
				toastMessage = userFacingMessage,
				isLocalized = true,
			}))
			return
		end

		local localizedToastString = getLocalizedToastStringFromHttpError(options.HttpError, options.StatusCode)
		if localizedToastString ~= nil then
			object:dispatch(SetCurrentToastMessage({
				toastType = ToastType.NetworkingError,
				toastMessage = localizedToastString,
			}))
		end
	end
end