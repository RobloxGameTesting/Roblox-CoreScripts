local RobloxAppUpdate = script:FindFirstAncestor("RobloxAppUpdate")
local parent = RobloxAppUpdate.Parent
local Types = require(RobloxAppUpdate.Types)
local Thunks = require(RobloxAppUpdate.Thunks)
local GetUpdateMessageType = Thunks.GetUpdateMessageType
local OpenCentralOverlayForUpdateRequiredPrompt = Thunks.OpenCentralOverlayForUpdateRequiredPrompt
local setNetworkingErrorToast = require(parent.RobloxAppToastsRodux).Thunks.SetNetworkingErrorToast

return function(callback, object, flag: boolean, p, p2: string, callback2)
	callback(GetUpdateMessageType(object, flag, p, p2))
		:andThen(function(p)
			if p then
				callback(
					OpenCentralOverlayForUpdateRequiredPrompt(
						object:canPerformBinaryUpdate(),
						false,
						p
					)
				)
			else
				callback2()
			end
		end)
		:catch(function(message)
			warn(message)
			callback(setNetworkingErrorToast({ HttpError = Enum.HttpError.OK }))
		end)
end