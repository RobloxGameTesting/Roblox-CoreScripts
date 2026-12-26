local ServiceLocator = require(script.ServiceLocator)

local function getService(p)
	return ServiceLocator.get(p)
end

local function setupMockServices(items)
	ServiceLocator.clear()
	for k, item in pairs(items) do
		ServiceLocator.register(k, item)
	end
end

return {
	ServiceLocator = ServiceLocator,
	getService = getService,
	setupMockServices = setupMockServices,
	["jest.config"] = script["jest.config"],
}