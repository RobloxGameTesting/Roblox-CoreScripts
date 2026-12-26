local InputDebugUtils = require(script.Parent.InputDebugUtils)

local InputDebugService = game:GetService("InputDebugService")

local InputDebugApi = {}

function InputDebugApi.setMonitoringEnabled(deviceMonitoringEnabled: boolean)
	InputDebugService:SetDeviceMonitoringEnabled(deviceMonitoringEnabled)
end

function InputDebugApi.getDevices()
	return InputDebugService:GetDevices()
end

function InputDebugApi.getStates()
	return InputDebugService:GetDeviceStates()
end

return InputDebugApi