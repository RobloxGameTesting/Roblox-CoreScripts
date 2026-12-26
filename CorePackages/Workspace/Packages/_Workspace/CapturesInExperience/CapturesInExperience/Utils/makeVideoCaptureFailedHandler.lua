local Package = script.Parent.Parent

local CapturesToastType = require(Package.Enums.CapturesToastType)
local ToastTriggered = require(Package.Actions.ToastTriggered)

local function makeVideoCaptureFailedHandler(callback)
	local function videoCaptureFailedHandler(videoCaptureResult)
		if videoCaptureResult == Enum.VideoCaptureResult.OtherError then
			callback(ToastTriggered(CapturesToastType.VideoCaptureOtherError))
		end
	end

	return videoCaptureFailedHandler
end

return makeVideoCaptureFailedHandler