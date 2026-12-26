local Package = script.Parent.Parent

local CapturesToastType = require(Package.Enums.CapturesToastType)
local ToastTriggered = require(Package.Actions.ToastTriggered)

local function makeVideoCaptureStartFailedHandler(callback)
	local function videoCaptureStartFailedHandler(videoCaptureStartedResult)
		if videoCaptureStartedResult == Enum.VideoCaptureStartedResult.CapturingAlready then
			callback(ToastTriggered(CapturesToastType.VideoCaptureInitializationCapturingAlreadyError))
		elseif videoCaptureStartedResult == Enum.VideoCaptureStartedResult.NoDeviceSupport then
			callback(ToastTriggered(CapturesToastType.VideoCaptureInitializationNoDeviceSupportError))
		elseif videoCaptureStartedResult == Enum.VideoCaptureStartedResult.NoSpaceOnDevice then
			callback(ToastTriggered(CapturesToastType.VideoCaptureInitializationNoSpaceOnDeviceError))
		elseif videoCaptureStartedResult == Enum.VideoCaptureStartedResult.OtherError then
			callback(ToastTriggered(CapturesToastType.VideoCaptureInitializationOtherError))
		end
	end

	return videoCaptureStartFailedHandler
end

return makeVideoCaptureStartFailedHandler