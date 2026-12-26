local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent

local Signals = require(parent.Signals)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local addSduiErrorContextFields = require(SduiCoreSystem.addSduiErrorContextFields)
local SduiLogger = require(SduiCoreSystem.SduiLogger)
local buildDataBindingSourcesForTemplate = require(SduiCoreSystem.ClientBinding.buildDataBindingSourcesForTemplate)

local buildAnalyticsContextForClientBinding = require(SduiCoreSystem.ClientBinding.buildAnalyticsContextForClientBinding)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local PropResultCategory = SduiClientBindingTypes.PropResultCategory
local ProtoVariableMapper = require(SduiCoreSystem.ClientBinding.ProtoVariableMapper)
local SduiParseHelpers = require(SduiCoreSystem.SduiParseHelpers)

local SharedFlags = require(parent.SharedFlags)
local FFlagSduiExperimentalComponent = SharedFlags.FFlagSduiExperimentalComponent
local FFlagSduiErrorPaths = SharedFlags.FFlagSduiErrorPaths
local FFlagSduiPreloadImageClientHint = SharedFlags.FFlagSduiPreloadImageClientHint

local SduiConfigTraits =
	if FFlagSduiPreloadImageClientHint then require(SduiCoreSystem.ClientBinding.SduiConfigTraits) else nil

local function buildProp(data, p, callback, state, p2, p3: string?)
	if data.oneof_prop and data.oneof_prop.value then
		local v = p3
		if FFlagSduiExperimentalComponent then
			local prop_builder = data.prop_builder
			if prop_builder ~= nil then
				v = prop_builder
			end
		end
		return buildProp(
			data.oneof_prop.value,
			p,
			callback,
			state,
			p2,
			v
		)
	end

	if typeof(data) == "table" and data.descriptor == nil then
		local propBuilder = state.getPropBuilder("ContainerProp")
		return propBuilder(nil, data, p, callback, state, p2)
	end

	local kind = data and data.kind and data.kind.type
	if kind == nil then
		error("No propDefinitionType provided")
	end

	if data.descriptor == nil then
		error(`No propDefinitionType descriptor provided for {kind}`)
	end
	local name = data.descriptor.name

	local v = FFlagSduiExperimentalComponent and p3 ~= nil
	local currentParserName = if v then p3 else name
	state.currentParserName = currentParserName

	local propBuilder = state.getPropBuilder(currentParserName, v)

	local value = data.kind and data.kind.value
	if value == nil then
		error(`No propDefinitionValue provided for {kind}`)
	end

	local v2, v3, v4 = propBuilder(
		kind,
		value,
		p,
		callback,
		state,
		p2
	)
	return v2, v3, v4
end

local function buildPropTable(items, p, callback, data, p2)
	local propsByMappedPropName = {}
	if items == nil then
		error("Attempt to buildPropTable with nil")
	end

	local currentComponentType = data.currentComponentType

	local propsByMappedPropName2, propsByMappedPropName3, mappedPropNameSet
	for k, item in items do
		local mappedPropName = ProtoVariableMapper.mapPropName(k)
		local success, result = pcall(function()
			local prop, v, v2 = buildProp(item, p, callback, data, p2)
			if v == PropResultCategory.PropSignal then
				if propsByMappedPropName2 == nil then
					propsByMappedPropName2 = {}
				end
				propsByMappedPropName2[mappedPropName] = prop
			elseif v == PropResultCategory.NestedComponentConfig then
				if propsByMappedPropName3 == nil then
					propsByMappedPropName3 = {}
				end
				propsByMappedPropName3[mappedPropName] = prop
			elseif v == PropResultCategory.NestedComponentConfigListPropSignal then
				if propsByMappedPropName2 == nil then
					propsByMappedPropName2 = {}
				end
				propsByMappedPropName2[mappedPropName] = prop
				if mappedPropNameSet == nil then
					mappedPropNameSet = {}
				end
				mappedPropNameSet[mappedPropName] = true
			elseif v == PropResultCategory.Failed then
				propsByMappedPropName[mappedPropName] = prop

				local v3 = {
					message = `ClientBinding - failed to build prop {mappedPropName}: {prop}, {v2}`,
					propName = `{mappedPropName}`,
					name = data.debugName,
					componentType = currentComponentType,
					parserName = item.descriptor.name,
					value = item,
				}
				if FFlagSduiErrorPaths then
					addSduiErrorContextFields(v3, data.errorContext)
				end
				SduiLogger.reportError(
					SduiErrors.SduiErrorType.FailedToParseProp,
					v3,
					data.appPage
				)
			elseif v == PropResultCategory.Literal then
				propsByMappedPropName[mappedPropName] = prop
			else
				local v3 = {
					message = `ClientBinding - unexpected propResultCategory: {v}. {mappedPropName}: {prop}, {v2}`,
					propName = `{mappedPropName}`,
					name = data.debugName,
					componentType = currentComponentType,
					parserName = item.descriptor.name,
					value = item,
				}
				if FFlagSduiErrorPaths then
					addSduiErrorContextFields(v3, data.errorContext)
				end
				SduiLogger.reportError(
					SduiErrors.SduiErrorType.FailedToParseProp,
					v3,
					data.appPage
				)
				propsByMappedPropName[mappedPropName] = prop
			end
		end)

		if not success then
			local v = {
				message = `ClientBinding - failed to build prop {mappedPropName}: {result}. {result}`,
				propName = `{mappedPropName}`,
				name = data.debugName,
				componentType = currentComponentType,
				parserName = item.descriptor.name,
				value = item,
			}
			if FFlagSduiErrorPaths then
				addSduiErrorContextFields(v, data.errorContext)
			end
			SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToParseProp, v, data.appPage)
		end
	end

	return propsByMappedPropName, propsByMappedPropName2, propsByMappedPropName3, mappedPropNameSet
end

local class = {
	__index = function(self, key)
		if key == "analyticsData" then
			return self.analyticsContext and self.analyticsContext.analyticsData
		end
		return nil
	end,
}

local function resolveComponentType(value)
	if FFlagSduiExperimentalComponent then
		local v
		if value.experimental_type then
			v = SduiComponentType[value.experimental_type]
		else
			local component_type = value.shared and value.shared.component_type
			if component_type then
				v = ProtoVariableMapper.mapUiComponentTypeToLua(component_type)
			end
		end
		if not v then
			error("Could not determine ui component type")
		end
		return v
	end

	local component_type = value.shared and value.shared.component_type
	if not component_type then
		error("Could not determine ui component type")
	end
	return (ProtoVariableMapper.mapUiComponentTypeToLua(component_type))
end

local function buildConfigForComponent(p, callback, state, p2, _, p3, options, p4: string?, kind: string?)
	if not p or not next(p) then
		error("Attempt to buildConfigForComponent with nil template")
	end
	local value = p.kind.value

	local componentType = resolveComponentType(value)
	local configForComponent
	if FFlagSduiErrorPaths then
		configForComponent = options or {}
		local errorContext = state.errorContext
		local v = if errorContext then errorContext.fullName else state.appPage
		local rctPath = if errorContext then errorContext.rctPath else nil
		local v2 = p4 or componentType or p.kind.type
		configForComponent.errorContext = {
			fullName = if kind and kind ~= "" then `{v}.{v2}[{kind}]` else `{v}.{v2}`,
			rctPath = if p4 then (if rctPath then `{rctPath}.{p4}` else p4) else rctPath,

			templateId = if p4
				then state.getTemplateIdForRCT and state.getTemplateIdForRCT(p4)
				else errorContext and errorContext.templateId,
		}

		state = table.clone(state)
		state.errorContext = configForComponent.errorContext
	end
	state.currentComponentType = componentType

	local v

	if p3 ~= nil then
		v = p3
	else
		local data = value.shared and value.shared.data or {}
		v = Signals.createComputed(function(p)
			local success, result = pcall(function()
				return buildDataBindingSourcesForTemplate(callback(p), data)
			end)
			if not success then
				local v = {
					name = state.debugName,
					componentType = componentType,
					message = SduiParseHelpers.stringifyValue(result),
				}
				if FFlagSduiErrorPaths then
					addSduiErrorContextFields(v, state.errorContext)
				end
				SduiLogger.reportError(
					SduiErrors.SduiErrorType.FailedToBuildBindingSources,
					v,
					state.appPage
				)
				return {}
			end
			return result
		end)
	end

	if not FFlagSduiErrorPaths then
		configForComponent = options or {}
	end
	configForComponent.__processed = true
	configForComponent.__isClientBinding = true
	configForComponent.componentType = componentType
	if FFlagSduiPreloadImageClientHint then
		SduiConfigTraits.stampTraits(configForComponent, p)
	end
	setmetatable(configForComponent, class)

	local propTable, propsByMappedPropName
	if value.shared and value.shared.analytics_data then
		propTable, propsByMappedPropName = buildPropTable(
			value.shared.analytics_data,
			v,
			callback,
			state,
			nil
		)
	end
	configForComponent.analyticsContext = buildAnalyticsContextForClientBinding(
		propTable,
		propsByMappedPropName,
		p2,
		state
	)

	if value.props then
		local propSignals, nestedComponentConfigs, nestedComponentConfigListPropSignalNames
		configForComponent.props, propSignals, nestedComponentConfigs, nestedComponentConfigListPropSignalNames = buildPropTable(
			value.props,
			v,
			callback,
			state,
			configForComponent.analyticsContext
		)
		if propSignals ~= nil and next(propSignals) then
			configForComponent.propSignals = propSignals
		end
		if nestedComponentConfigs ~= nil and next(nestedComponentConfigs) then
			configForComponent.nestedComponentConfigs = nestedComponentConfigs
		end
		if nestedComponentConfigListPropSignalNames ~= nil and next(nestedComponentConfigListPropSignalNames) then
			configForComponent.nestedComponentConfigListPropSignalNames = nestedComponentConfigListPropSignalNames
		end
	end

	if value.shared and value.shared.is_component_filtered then
		local is_component_filtered = value.shared.is_component_filtered
		local success, result, v2, v3 = pcall(function()
			return buildProp(
				is_component_filtered,
				v,
				callback,
				state,
				configForComponent.analyticsContext
			)
		end)
		if not success or v3 or v2 == PropResultCategory.Failed then
			local stringifyValue
			if v3 then
				stringifyValue = SduiParseHelpers.stringifyValue(v3)
			else
				stringifyValue = SduiParseHelpers.stringifyValue(result)
			end
			local value2 = SduiParseHelpers.stringifyValue(is_component_filtered)
			local v4 = {
				message = `Failed to build is_component_filtered prop: {stringifyValue}`,
				name = state.debugName,
				componentType = componentType,
				value = value2,
			}
			if FFlagSduiErrorPaths then
				addSduiErrorContextFields(v4, state.errorContext)
			end
			SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToParseProp, v4, state.appPage)
		elseif v2 == PropResultCategory.PropSignal then
			configForComponent.isComponentFilteredSignal = result
		elseif v2 == PropResultCategory.Literal then
			function configForComponent.isComponentFilteredSignal()
				return { data = result }
			end
		end
	end

	return configForComponent
end

return {
	buildPropTable = buildPropTable,
	buildProp = buildProp,
	buildConfigForComponent = buildConfigForComponent,
}