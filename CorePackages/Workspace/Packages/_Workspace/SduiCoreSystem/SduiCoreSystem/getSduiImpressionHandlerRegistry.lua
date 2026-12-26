local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local SduiImpressionEventType = require(SduiCoreSystem.SduiImpressionEventType)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)

local function createSduiImpressionHandlerRegistry()
	local impressionHandlerConfigs = {}

	local function getImpressionHandlerConfig(key)
		local impressionHandlerConfig = impressionHandlerConfigs[key]

		if impressionHandlerConfig and not impressionHandlerConfig.handler and impressionHandlerConfig.lazyHandler then
			impressionHandlerConfig.handler = impressionHandlerConfig.lazyHandler()
		end
		return impressionHandlerConfig
	end

	local function registerImpressionHandlerConfig(key, impressionHandlerConfig) -- 1 equivalent call inferred from this helper
		impressionHandlerConfigs[key] = impressionHandlerConfig
	end

	local function registerImpressionHandlerConfigs(items)
		for k, item in items do
			registerImpressionHandlerConfig(k, item) -- inferred equivalent call
		end
	end

	local function debug_clear()
		table.clear(impressionHandlerConfigs)
	end

	local function debug_getRegisteredImpressionHandlerConfigs()
		return impressionHandlerConfigs
	end

	return {
		getImpressionHandlerConfig = getImpressionHandlerConfig,
		registerImpressionHandlerConfig = registerImpressionHandlerConfig,
		registerImpressionHandlerConfigs = registerImpressionHandlerConfigs,
		debug_clear = debug_clear,
		debug_getRegisteredImpressionHandlerConfigs = debug_getRegisteredImpressionHandlerConfigs,
	}
end

local sduiImpressionHandlerRegistry
local function getSduiImpressionHandlerRegistry()
	if sduiImpressionHandlerRegistry == nil then
		sduiImpressionHandlerRegistry = createSduiImpressionHandlerRegistry()
	end
	return sduiImpressionHandlerRegistry
end

return getSduiImpressionHandlerRegistry