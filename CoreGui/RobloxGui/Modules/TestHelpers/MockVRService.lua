local MockVRService = {}
MockVRService.__index = MockVRService

function MockVRService:GetPropertyChangedSignal(kind: string)
	if kind == "VRDeviceAvailable" then
		return self._vrDeviceAvailableChanged.Event
	end
	error(("%s is not a valid property name"):format(tostring(kind)))
end

function MockVRService:toggleHeadsetConnectionState()
	local vrDeviceAvailable = not self.VRDeviceAvailable
	self.VRDeviceAvailable = vrDeviceAvailable

	self._vrDeviceAvailableChanged:Fire(vrDeviceAvailable)
end

function MockVRService.new()
	local self = {
		VRDeviceAvailable = true,
		_vrDeviceAvailableChanged = Instance.new("BindableEvent"),
	}
	setmetatable(self, { __index = MockVRService })
	return self
end

return MockVRService