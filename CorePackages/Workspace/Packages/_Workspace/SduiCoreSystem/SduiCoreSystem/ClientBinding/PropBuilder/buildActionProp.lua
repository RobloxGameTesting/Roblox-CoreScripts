local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local parent = SduiCoreSystem.Parent
local Signals = require(parent.Signals)

local SduiErrors = require(SduiCoreSystem.SduiErrors)
local SduiLogger = require(SduiCoreSystem.SduiLogger)
local createSduiErrorLogger = require(SduiCoreSystem.createSduiErrorLogger)
local getSduiActionHandlerRegistry = require(SduiCoreSystem.getSduiActionHandlerRegistry)

local getSduiServiceDependenciesStore = require(SduiCoreSystem.ClientBinding.getSduiServiceDependenciesStore)
local logActionTelemetry = require(SduiCoreSystem.Analytics.logActionTelemetry)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local PropResultCategory = SduiClientBindingTypes.PropResultCategory
local ProtoVariableMapper = require(SduiCoreSystem.ClientBinding.ProtoVariableMapper)
local SduiClientBindingBuilder = require(SduiCoreSystem.ClientBinding.SduiClientBindingBuilder)
local buildPropTable = SduiClientBindingBuilder.buildPropTable
local SduiActionType = require(SduiCoreSystem.SduiActionType)
local SduiPropUtils = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiPropUtils)
local SduiConfigTypes = require(SduiCoreSystem.SduiConfigTypes)
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths
local FFlagSduiExperimentalComponent = require(parent.SharedFlags).FFlagSduiExperimentalComponent

local function mergeTemplateParamsWithOverrides(p, items)
	if typeof(items) ~= "table" then
		return p
	end
	local clone = if p then table.clone(p) else {}
	for k, item in items do
		clone[k] = item
	end
	return clone
end

local function buildActionProp(kind: string, data, p, p2, data2, p3)
	local currentComponentType = data2.currentComponentType
	local currentParserName = data2.currentParserName

	if kind == "value" then
		local v
		local success, result = pcall(function()
			local appPage = data2.appPage
			local value = typeof(data) == "table" and data.kind and data.kind.value or nil

			local experimental_type = if FFlagSduiExperimentalComponent and value then value.experimental_type else nil

			if experimental_type then
				v = SduiActionType[experimental_type]
			elseif value and value.action_type then
				v = ProtoVariableMapper.mapActionTypeToLua(value.action_type)
			else
				v = nil
			end

			if not v then
				error(
					`Could not map actionType: {experimental_type or value and value.action_type}`
				)
			end

			local sduiActionHandlerRegistry = getSduiActionHandlerRegistry()
			local actionHandlerConfig = sduiActionHandlerRegistry.getActionHandlerConfig(v)

			if not actionHandlerConfig then
				error(`Could not find action for actionType: {v}`)
			end

			local function fn(_, p4, items)
				local dependencies = getSduiServiceDependenciesStore().getDependencies(appPage)
				if FFlagSduiErrorPaths and dependencies and dependencies.logger then
					local clone = table.clone(dependencies)
					clone.logger = createSduiErrorLogger(
						dependencies.logger,
						data2.errorContext,
						v
					)
					dependencies = clone
				end
				local v2 = {
					dependencies = dependencies,
					appPage = appPage,
					configKey = data2.configKey,
				}

				local telemetryHandler
				if data and data.telemetry_handler then
					local telemetry_handler = data.telemetry_handler
					if telemetry_handler.kind and telemetry_handler.kind.type then
						local prop, v3 = SduiClientBindingBuilder.buildProp(
							telemetry_handler,
							p,
							p2,
							data2,
							p3
						)
						if v3 == PropResultCategory.PropSignal then
							telemetryHandler = prop(false).data
						else
							telemetryHandler = prop
						end
					end
				end
				local skipUnifiedLogging
				if data and data.skip_unified_logging then
					local skip_unified_logging = data.skip_unified_logging
					if skip_unified_logging.kind and skip_unified_logging.kind.type then
						local prop, v3 = SduiClientBindingBuilder.buildProp(
							skip_unified_logging,
							p,
							p2,
							data2,
							p3
						)
						if v3 == PropResultCategory.PropSignal then
							skipUnifiedLogging = prop(false).data
						else
							skipUnifiedLogging = prop
						end
					end
				end
				local action_params = value and value.action_params
				local state = {
					actionType = v,
					telemetryHandler = telemetryHandler,
					skipUnifiedLogging = skipUnifiedLogging,
				}
				local v3
				if action_params and next(action_params) then
					local propTable, v4 = buildPropTable(action_params, p, p2, data2, p3)
					if v4 then
						for k, fn2 in v4 do
							propTable[k] = fn2(false).data
						end
					end
					v3 = propTable
				end
				state.actionParams = mergeTemplateParamsWithOverrides(v3, items)

				logActionTelemetry(
					telemetryHandler,
					actionHandlerConfig,
					state,
					p3,
					v2
				)
				if actionHandlerConfig.handler then
					return actionHandlerConfig.handler(state, p3, v2, p4)
				end
			end
			return fn
		end)

		if success then
			return result, PropResultCategory.Literal
		end
		local function fn(_, _, _)
			SduiLogger.reportCounter(SduiErrors.SduiCounterName.ExecutedInvalidAction, {
				name = v,
				componentType = currentComponentType,
				parserName = currentParserName,
			})
		end

		return fn, PropResultCategory.Failed, result
	elseif kind == "conditional" then
		local conditionalPropValue = SduiPropUtils.generateConditionalPropValue(
			data,
			p,
			data2,
			p3,
			p2,
			buildActionProp
		)
		return conditionalPropValue, PropResultCategory.PropSignal
	end
	error(`Could not build prop. Unknown propDefinitionType: {kind}`)
end

return buildActionProp