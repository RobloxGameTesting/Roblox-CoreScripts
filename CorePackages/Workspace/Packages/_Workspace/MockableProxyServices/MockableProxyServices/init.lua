local MockableProxyServices = {
	["jest.config"] = script["jest.config"],
	game = game,
	waitProxy = function(p: number)
		wait(p)
	end,
	settingsProxy = function()
		return settings()
	end,
}

setmetatable(MockableProxyServices, {
	__index = function(self, key)
		return game:GetService(key)
	end,
})

return MockableProxyServices