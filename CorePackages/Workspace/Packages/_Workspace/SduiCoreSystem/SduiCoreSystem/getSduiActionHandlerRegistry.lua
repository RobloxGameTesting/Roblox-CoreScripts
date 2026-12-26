local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local SduiActionType = require(SduiCoreSystem.SduiActionType)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)

local function createSduiActionHandlerRegistry()
	local actionHandlerConfigs = {}

	local function getActionHandlerConfig(key)
		local actionHandlerConfig = actionHandlerConfigs[key]

		if actionHandlerConfig and not actionHandlerConfig.handler and actionHandlerConfig.lazyHandler then
			actionHandlerConfig.handler = actionHandlerConfig.lazyHandler()
		end
		if actionHandlerConfig and not actionHandlerConfig.telemetryHandler then
			local lazyTelemetryHandler = actionHandlerConfig.lazyTelemetryHandler
			if lazyTelemetryHandler then
				actionHandlerConfig.telemetryHandler = lazyTelemetryHandler()
			end
		end
		return actionHandlerConfig
	end

	local function registerActionHandlerConfig(key, actionHandlerConfig) -- 1 equivalent call inferred from this helper
		actionHandlerConfigs[key] = actionHandlerConfig
	end

	local function registerActionHandlerConfigs(items)
		for k, item in items do
			registerActionHandlerConfig(k, item) -- inferred equivalent call
		end
	end

	local function getRegisteredActionTypes()
		local registeredActionTypes = {}
		for registeredActionType in actionHandlerConfigs do
			table.insert(registeredActionTypes, registeredActionType)
		end
		table.sort(registeredActionTypes)
		return registeredActionTypes
	end

	local function debug_clear()
		table.clear(actionHandlerConfigs)
	end

	local function debug_getRegisteredActionHandlerConfigs()
		return actionHandlerConfigs
	end

	return {
		getActionHandlerConfig = getActionHandlerConfig,
		registerActionHandlerConfig = registerActionHandlerConfig,
		registerActionHandlerConfigs = registerActionHandlerConfigs,
		getRegisteredActionTypes = getRegisteredActionTypes,
		debug_clear = debug_clear,
		debug_getRegisteredActionHandlerConfigs = debug_getRegisteredActionHandlerConfigs,
	}
end

local sduiActionHandlerRegistry
local function getSduiActionHandlerRegistry()
	if sduiActionHandlerRegistry == nil then
		sduiActionHandlerRegistry = createSduiActionHandlerRegistry()
	end
	return sduiActionHandlerRegistry
end

return getSduiActionHandlerRegistry