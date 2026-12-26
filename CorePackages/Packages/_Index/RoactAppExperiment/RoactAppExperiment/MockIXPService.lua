local MockIXPService = {}
MockIXPService.__index = MockIXPService

function MockIXPService.new(browserTrackerLayerData, userLayerData, flag, initializeDelay, userId: number?)
	local self = {
		_browserTrackerLoadingStatus = Enum.IXPLoadingStatus.Initialized,
		_userLoadingStatus = flag and Enum.IXPLoadingStatus.Initialized or Enum.IXPLoadingStatus.None,
		_userId = userId or 0,
		_browserTrackerLayerData = browserTrackerLayerData,
		_userLayerData = userLayerData,
		_initializeDelay = initializeDelay or 0.1,
		_exposureEventsFired = {},
	}

	self._browserTrackerBindableEvent = Instance.new("BindableEvent")
	self.OnBrowserTrackerLayerLoadingStatusChanged = self._browserTrackerBindableEvent.Event

	self._userBindableEvent = Instance.new("BindableEvent")
	self.OnUserLayerLoadingStatusChanged = self._userBindableEvent.Event

	setmetatable(self, MockIXPService)
	return self
end

function MockIXPService:_SetBrowserTrackerIXPLoadingStatus(browserTrackerLoadingStatus)
	if self._browserTrackerLoadingStatus ~= browserTrackerLoadingStatus then
		self._browserTrackerLoadingStatus = browserTrackerLoadingStatus
		self._browserTrackerBindableEvent:Fire(browserTrackerLoadingStatus)
	end
end

function MockIXPService:_SetUserIXPLoadingStatus(userLoadingStatus, userId)
	if self._userLoadingStatus ~= userLoadingStatus or self._userId ~= userId then
		self._userLoadingStatus = userLoadingStatus
		self._userId = userId
		self._userBindableEvent:Fire(self._userLoadingStatus, self._userId)
	end
end

function MockIXPService:RegisterUserLayers(_) end

function MockIXPService:InitializeUserLayers(userId)
	if self._userLoadingStatus ~= Enum.IXPLoadingStatus.Initialized or self._userId ~= 0 and userId ~= self._userId then
		self:_SetUserIXPLoadingStatus(Enum.IXPLoadingStatus.Pending, userId)
		spawn(function()
			wait(self._initializeDelay)
			self:_SetUserIXPLoadingStatus(Enum.IXPLoadingStatus.Initialized, userId)
		end)
	end
end

function MockIXPService:GetBrowserTrackerLayerVariables(key)
	if self._browserTrackerLoadingStatus == Enum.IXPLoadingStatus.Initialized then
		return self._browserTrackerLayerData[key]
	end
	return {}
end

function MockIXPService:GetUserLayerVariables(key)
	if self._userLoadingStatus == Enum.IXPLoadingStatus.Initialized then
		return self._userLayerData[key]
	end
	return {}
end

function MockIXPService:ClearUserLayers()
	self._userLoadingStatus = Enum.IXPLoadingStatus.None
	self._userId = 0
	self._userBindableEvent:Fire(self._userLoadingStatus, self._userId)
end

function MockIXPService:GetBrowserTrackerLayerLoadingStatus()
	return self._browserTrackerLoadingStatus
end

function MockIXPService:GetUserLayerLoadingStatus()
	return self._userLoadingStatus
end

function MockIXPService:GetBrowserTrackerStatusForLayer(_)
	return self._browserTrackerLoadingStatus
end

function MockIXPService:GetUserStatusForLayer(_)
	return self._userLoadingStatus
end

function MockIXPService:LogUserLayerExposure(p)
	table.insert(self._exposureEventsFired, p)
end

function MockIXPService:LogBrowserTrackerLayerExposure(p)
	table.insert(self._exposureEventsFired, p)
end

return MockIXPService