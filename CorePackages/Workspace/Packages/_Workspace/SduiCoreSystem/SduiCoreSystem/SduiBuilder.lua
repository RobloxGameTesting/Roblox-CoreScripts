local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local Cryo = require(parent.Cryo)
local tutils = require(parent.tutils)

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiBuilderProcessingPhase = SduiBuilderTypes.SduiBuilderProcessingPhase
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)
local SduiConfigTypes = require(SduiCoreSystem.SduiConfigTypes)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local SduiErrorType = SduiErrors.SduiErrorType
local parseProps = require(SduiCoreSystem.parseProps)
local validateInterface = require(SduiCoreSystem.validateInterface)
local UiComponentInterface = SduiConfigTypes.UiComponentInterface

local SduiCompat = require(parent.SduiCompat)
local mapServerBindingProps = SduiCompat.mapServerBindingProps
local ServerBindingPropMap = SduiCompat.ServerBindingPropMap
local SduiUsageRecorder = require(SduiCoreSystem.Analytics.SduiUsageRecorder)
local recordV1ComponentUsage = require(SduiCoreSystem.Analytics.recordV1ComponentUsage)

local v = {}

local function getComponentType(p, p2)
	if not p.__isClientBinding and p2.templateRegistry:shouldResolveTemplate(p) then
		p2.templateRegistry:resolveTemplateForConfig(p, p2)
	end

	return p.componentType
end

local function buildAnalyticsContext(p, data, p2)
	data = data or v

	local analyticsData = p.analyticsData or v
	local joined = Cryo.Dictionary.join(
		data.ancestorAnalyticsData or v,
		data.analyticsData or v
	)

	local getCollectionData = data.getCollectionData

	if p2 then
		analyticsData = Cryo.Dictionary.join(analyticsData, p2)
	end

	return {
		analyticsData = analyticsData,
		ancestorAnalyticsData = joined,
		getCollectionData = getCollectionData,
	}
end

local function tryCreateEagerProcessedComponentConfig(p, data, name: string, p2, flag: boolean?)
	local instrumentation = data.dependencies.instrumentation
	instrumentation:startTimerFlow("EagerProcess")

	if not p then
		data.dependencies.logger.reportError(SduiErrorType.NilComponentConfig, { name = name }, data.appPage)
		instrumentation:stopTimerFlow("EagerProcess", data, true)
		return false, p
	end
	assert(p, "componentConfig must exist")

	if p.__processed then
		data.dependencies.logger.reportError(SduiErrorType.EagerReprocessing, {
			message = "Eagerly evaluating a component that has already been processed",
			componentType = p.componentType,
			name = name,
		}, data.appPage)
		instrumentation:stopTimerFlow("EagerProcess", data, true)
		return true, p
	end

	local value = if flag then tutils.deepCopy(p) else p

	if data.templateRegistry:shouldResolveTemplate(value) then
		local props = value.props
		if props and props.itemTemplateKey then
			if props.items then
				for _, item in props.items do
					if item.templateKey == nil then
						item.templateKey = props.itemTemplateKey
					end
				end
			elseif props.item and props.item.templateKey == nil then
				props.item.templateKey = props.itemTemplateKey
			end
		end

		local templateForConfig = data.templateRegistry:resolveTemplateForConfig(value, data)
		if not templateForConfig then
			instrumentation:stopTimerFlow("EagerProcess", data, true)
			return false, p
		end
	end

	local componentType = value.componentType

	local component = data.componentDefinitions:getComponent(componentType)
	if component == nil then
		data.dependencies.logger.reportError(SduiErrorType.NoComponentRegistered, {
			componentType = componentType,
			name = name,
		}, data.appPage)
		instrumentation:stopTimerFlow("EagerProcess", data, true)
		return false, p
	end

	local success, result = validateInterface(value, UiComponentInterface, false)
	if not success then
		data.dependencies.logger.reportError(SduiErrorType.InvalidComponentConfig, {
			message = `(Eager) Invalid config for component. err: {result}`,
			componentType = componentType,
			name = name,
			value = value,
		}, data.appPage)
		instrumentation:stopTimerFlow("EagerProcess", data, true)
		return false, p
	end

	if value.props then
		local mapped, list = mapServerBindingProps(value.props, ServerBindingPropMap)
		if mapped then
			for k, v in mapped do
				value.props[k] = v
			end
		end
		if list then
			data.dependencies.logger.reportError(SduiErrorType.UnmappedServerBindingProp, {
				componentType = componentType,
				name = name,
				message = `Unmapped PascalCase props detected: {table.concat(list, ", ")}. These props will not reach the camelCase component.`,
			}, data.appPage)
		end
	end

	if not value.__usageRecorded then
		recordV1ComponentUsage(data.appPage, value)
		value.__usageRecorded = true
		SduiUsageRecorder.scheduleFlush()
	end

	if value.props then
		parseProps(
			componentType,
			value.props,
			name,
			data,
			p2,
			nil,
			SduiBuilderProcessingPhase.Eager
		)
	end

	if value.conditionalProps then
		for _, conditionalProp in value.conditionalProps do
			local propOverrides, list = mapServerBindingProps(conditionalProp.propOverrides, ServerBindingPropMap)
			if propOverrides then
				for k, propOverride in propOverrides do
					conditionalProp.propOverrides[k] = propOverride
				end
			end
			if list then
				data.dependencies.logger.reportError(SduiErrorType.UnmappedServerBindingProp, {
					componentType = componentType,
					name = name,
					message = `Unmapped PascalCase conditional props detected: {table.concat(list, ", ")}. These props will not reach the camelCase component.`,
				}, data.appPage)
			end
			parseProps(
				componentType,
				conditionalProp.propOverrides,
				name,
				data,
				p2,
				nil,
				SduiBuilderProcessingPhase.Eager
			)
		end
	end

	local propInterface = data.componentDefinitions:getPropInterface(componentType)
	if propInterface then
		local success2, message = validateInterface(value.props, propInterface)
		if not success2 then
			data.dependencies.logger.reportError(SduiErrorType.InvalidProps, {
				componentType = componentType,
				name = name,
				message = message,
			}, data.appPage)
			instrumentation:stopTimerFlow("EagerProcess", data, true)
			return false, p
		end
	end

	value.__processed = true

	instrumentation:stopTimerFlow("EagerProcess", data)
	return true, value
end

return {
	getComponentType = getComponentType,
	buildAnalyticsContext = buildAnalyticsContext,
	tryCreateEagerProcessedComponentConfig = tryCreateEagerProcessedComponentConfig,
}