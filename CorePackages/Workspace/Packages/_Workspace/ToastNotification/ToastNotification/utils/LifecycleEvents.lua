local LifecycleEvents = {}

LifecycleEvents.ToastEvents = {
	AttemptDisplay = "ToastNotifications.displayToastNotification",
	Display = "ToastNotifications.displayedToastNotification",
	Update = "ToastNotifications.updatedToastNotification",
	UserAction = "ToastNotifications.UserActionOnToastNotification",
}

LifecycleEvents.RegisteredCallbacks = {}

function LifecycleEvents:DispatchEvent(key: string, key2: string, p)
	local v = self.RegisteredCallbacks[key2] and self.RegisteredCallbacks[key2][key]
	if v then
		for callback in v do
			task.spawn(callback, p)
		end
	end
end

function LifecycleEvents:RemoveCallback(key: string, key2: string, callback)
	local v = self.RegisteredCallbacks[key2] and self.RegisteredCallbacks[key2][key]
	if not v then
		return
	end
	v[callback] = nil
	if not next(v) then
		self.RegisteredCallbacks[key2][key] = nil
		if not next(self.RegisteredCallbacks[key2]) then
			self.RegisteredCallbacks[key2] = nil
		end
	end
end

function LifecycleEvents:RegisterCallback(key: string, key2: string, callback)
	if not self.RegisteredCallbacks[key2] then
		self.RegisteredCallbacks[key2] = {}
	end
	if not self.RegisteredCallbacks[key2][key] then
		self.RegisteredCallbacks[key2][key] = {}
	end
	self.RegisteredCallbacks[key2][key][callback] = true
	return function()
		self:RemoveCallback(key, key2, callback)
	end
end

return LifecycleEvents