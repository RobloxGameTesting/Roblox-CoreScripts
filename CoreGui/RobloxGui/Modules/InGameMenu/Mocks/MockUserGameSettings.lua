local MockUserGameSettings = {}
MockUserGameSettings.__index = MockUserGameSettings

function MockUserGameSettings.new()
	local bindableEvent = Instance.new("BindableEvent")

	local self = {
		FullscreenChanged = {
			Connect = function(_, onEvent)
				return bindableEvent.Event:Connect(onEvent)
			end,
			GoFullscreen = function()
				bindableEvent:Fire(true)
			end,
		},
	}

	setmetatable(self, { __index = MockUserGameSettings })
	return self
end

function MockUserGameSettings:InFullScreen(): boolean
	return false
end

return MockUserGameSettings