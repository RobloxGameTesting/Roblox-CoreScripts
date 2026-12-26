local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Promise = require(parent.Promise)

local AuthPlatformDisconnect = require(AuthCommon.Http.Requests.AuthPlatformDisconnect)

local defineFastFlag = game:DefineFastFlag("EnableConsoleDisconnectNetworkingErrorToast", false)
local setNetworkingErrorToast = require(parent.RobloxAppToastsRodux).Thunks.SetNetworkingErrorToast

local function ConsoleDisconnect(p, p2, callback)
	return function(object)
		return AuthPlatformDisconnect(p):andThen(function()
			object:dispatch(callback(p, p2))
			return Promise.resolve()
		end, function(networkingErrorToast)
			if defineFastFlag then
				object:dispatch(setNetworkingErrorToast(networkingErrorToast))
			end
			return Promise.reject(networkingErrorToast)
		end)
	end
end

return ConsoleDisconnect