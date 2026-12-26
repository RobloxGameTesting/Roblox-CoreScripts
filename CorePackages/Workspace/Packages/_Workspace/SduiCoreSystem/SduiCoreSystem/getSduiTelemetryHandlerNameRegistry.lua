local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)

local function createSduiTelemetryHandlerNameRegistry()
	local dict = {}

	local function getTelemetryHandler(key: string)
		local entry = dict[key]
		if entry == nil then
			return nil
		end

		if not entry.handler and entry.lazyHandler then
			entry.handler = entry.lazyHandler()
		end
		return entry.handler
	end

	local function registerTelemetryHandler(key: string, item) -- 1 equivalent call inferred from this helper
		dict[key] = item
	end

	local function registerTelemetryHandlers(items)
		for k, item in items do
			registerTelemetryHandler(k, item) -- inferred equivalent call
		end
	end

	local function debug_clear()
		table.clear(dict)
	end

	local function debug_getRegisteredConfigs()
		return dict
	end

	return {
		getTelemetryHandler = getTelemetryHandler,
		registerTelemetryHandler = registerTelemetryHandler,
		registerTelemetryHandlers = registerTelemetryHandlers,
		debug_clear = debug_clear,
		debug_getRegisteredConfigs = debug_getRegisteredConfigs,
	}
end

local sduiTelemetryHandlerNameRegistry
local function getSduiTelemetryHandlerNameRegistry()
	if sduiTelemetryHandlerNameRegistry == nil then
		sduiTelemetryHandlerNameRegistry = createSduiTelemetryHandlerNameRegistry()
	end
	return sduiTelemetryHandlerNameRegistry
end

return getSduiTelemetryHandlerNameRegistry