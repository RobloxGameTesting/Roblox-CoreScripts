local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local parent = SduiCoreSystem.Parent
local ServiceContractsProto = require(parent.ServiceContractsProto)

local getPropBuilder = require(SduiCoreSystem.ClientBinding.PropBuilder.getPropBuilder)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local addSduiErrorContextFields = require(SduiCoreSystem.addSduiErrorContextFields)
local SduiLogger = require(SduiCoreSystem.SduiLogger)
local FFlagSduiSharedLocalizedLiterals = require(parent.SharedFlags).FFlagSduiSharedLocalizedLiterals
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths

local function getLocalizedLiteralResolver(localizedLiterals, appPage: string, getLocalizedLiteral) -- 1 equivalent call inferred from this helper
	return function(data, p)
		if typeof(data) ~= "table" or not data.map_key then
			local v = {
				message = `Invalid translationRef: expected table with map_key, got {typeof(data)}`,
			}
			if FFlagSduiErrorPaths then
				addSduiErrorContextFields(v, p)
			end
			SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToResolveLocalizedLiteral, v, appPage)
			return nil
		end
		local map_key = data.map_key

		local localizedLiteral
		if FFlagSduiSharedLocalizedLiterals then
			localizedLiteral = getLocalizedLiteral(map_key)
		else
			localizedLiteral = localizedLiterals and localizedLiterals[map_key]
		end
		if localizedLiteral == nil then
			local v = {
				message = `Could not find localized literal for mapKey: {tostring(map_key)}, namespace: {data.namespace}, key: {data.key}`,
			}
			if FFlagSduiErrorPaths then
				addSduiErrorContextFields(v, p)
			end
			SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToResolveLocalizedLiteral, v, appPage)
		end
		return localizedLiteral
	end
end

local function createBuilderConfig(data)
	return {
		appPage = data.appPage,
		debugName = data.debugName,
		getTemplateForRobloxComponent = data.getTemplateForRobloxComponent,
		getTemplateIdForRCT = if FFlagSduiErrorPaths then data.getTemplateIdForRCT else nil,

		getPropBuilder = getPropBuilder,
		resolveLocalizedLiteral = getLocalizedLiteralResolver( -- inferred equivalent call
			data.localizedLiterals,
			data.appPage,
			if FFlagSduiSharedLocalizedLiterals then data.getLocalizedLiteral else nil
		),

		configKey = data.configKey,
	}
end

return createBuilderConfig