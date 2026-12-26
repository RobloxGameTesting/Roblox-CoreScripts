local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths
local FFlagSduiSignalStateNoStaleRead = require(parent.SharedFlags).FFlagSduiSignalStateNoStaleRead
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local tutils = require(parent.tutils)

local compareSduiProps = require(SduiCoreSystem.compareSduiProps)
local SduiErrorType = require(SduiCoreSystem.SduiErrors).SduiErrorType
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiConfigTypes = require(SduiCoreSystem.SduiConfigTypes)
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)
local getSduiComponentRegistry = require(SduiCoreSystem.getSduiComponentRegistry)
local validateInterface = require(SduiCoreSystem.validateInterface)
local useCurrentSignalState = require(SduiCoreSystem.useCurrentSignalState)
local createSduiErrorLogger = require(SduiCoreSystem.createSduiErrorLogger)

local function SduiErrorComponent(_)
	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 100, 0, 100),
	})
end

local v = {}

local function useComponentSduiContext(data)
	local sduiContext = data.sduiContext
	local errorContext = data.componentConfig.errorContext
	return React.useMemo(function()
		local clone = table.clone(sduiContext)
		clone.dependencies = table.clone(sduiContext.dependencies)
		clone.dependencies.logger = createSduiErrorLogger(sduiContext.dependencies.logger, errorContext or v)
		return clone
	end, { sduiContext, errorContext })
end

local function buildWrappedComponent(callback, data, sduiContext, items)
	local componentType = data.componentConfig.componentType

	if data.localAnalyticsData then
		data.componentConfig.analyticsContext.setLocalAnalyticsData(data.localAnalyticsData)
	end

	local clone = if data.componentConfig.props then table.clone(data.componentConfig.props) else {}

	local v2
	if data.componentConfig.nestedComponentConfigListPropSignalNames then
		v2 = data.componentConfig.nestedComponentConfigListPropSignalNames
	else
		v2 = v
	end

	if items then
		for k, item in items do
			if not item.isNestedComponentConfig and not v2[k] then
				clone[k] = item.data
			end
		end
	end

	if data.extraLocalProps then
		for k, extraLocalProp in data.extraLocalProps do
			clone[k] = extraLocalProp
		end
	end
	clone.componentConfig = data.componentConfig
	clone.sduiContext = sduiContext
	clone.debugName = data.debugName
	clone.analyticsContext = data.componentConfig.analyticsContext

	local clone2
	if items then
		for k, item in items do
			if item.isNestedComponentConfig then
				if clone2 == nil then
					if data.componentConfig.nestedComponentConfigs then
						clone2 = table.clone(data.componentConfig.nestedComponentConfigs)
					else
						clone2 = {}
					end
				end
				clone2[k] = item.data
			end
		end
	end
	local componentConfigs = clone2 or data.componentConfig.nestedComponentConfigs

	if componentConfigs then
		for k, componentConfig in componentConfigs do
			local result = callback(componentConfig)
			clone[k] = React.createElement(result, {
				sduiContext = sduiContext,
				componentConfig = componentConfig,
				debugName = `{data.debugName}.{k}`,
			})
		end
	end

	if items and next(v2) then
		for k in v2 do
			local item = items[k]
			if item then
				local data2 = item.data
				if data2 then
					local children = {}
					for layoutOrder, componentConfig in data2 do
						local result = callback(componentConfig)

						local text = `{k}_{layoutOrder}_{componentConfig.componentType}`
						children[text] = React.createElement(result, {
							sduiContext = sduiContext,
							componentConfig = componentConfig,
							extraLocalProps = { layoutOrder = layoutOrder },
							debugName = `{data.debugName}.{k}[{layoutOrder}]`,
						})
					end
					clone[k] = children
				end
			end
		end
	end

	local componentDefinition = getSduiComponentRegistry().getComponentDefinition(componentType)
	local component = componentDefinition and componentDefinition.component or nil

	if component == nil then
		sduiContext.dependencies.logger.reportError(SduiErrorType.NoComponentRegistered, {
			componentType = componentType,
			name = data.debugName,
		}, sduiContext.appPage)
		return React.createElement(SduiErrorComponent)
	end

	local propInterface = componentDefinition and componentDefinition.propInterface
	if propInterface and not validateInterface(clone, propInterface) then
		return nil
	end

	return React.createElement(component, clone)
end

local function createSduiClientBindingWrappers(callback)
	local sduiClientBindingThinWrapper = React.memo(function(data)
		local sduiContext = data.sduiContext
		if FFlagSduiErrorPaths then
			sduiContext = useComponentSduiContext(data)
		end
		return buildWrappedComponent(callback, data, sduiContext)
	end, compareSduiProps)

	local sduiDataBindingWrapper = React.memo(function(data)
		local sduiContext = data.sduiContext
		if FFlagSduiErrorPaths then
			sduiContext = useComponentSduiContext(data)
		end
		local propSignals = data.componentConfig.propSignals
		local isComponentFilteredSignal = data.componentConfig.isComponentFilteredSignal
		local extraLocalPropSignals = data.extraLocalPropSignals

		local computed = React.useMemo(
			function()
				assert(
					propSignals or isComponentFilteredSignal or extraLocalPropSignals,
					"propSignals, isComponentFilteredSignal, or extraLocalPropSignals must exist"
				)

				return Signals.createComputed(function(p)
					local result = {}
					if propSignals then
						for k, propSignal in propSignals do
							result[k] = propSignal(p)
						end
					end

					if extraLocalPropSignals then
						for k, extraLocalPropSignal in extraLocalPropSignals do
							result[k] = { data = extraLocalPropSignal(p) }
						end
					end
					if isComponentFilteredSignal and isComponentFilteredSignal(p).data == true then
						result.__isComponentFiltered = true
					end
					return result
				end, tutils.shallowEqual)
			end,
			{
				propSignals,
				isComponentFilteredSignal,
				extraLocalPropSignals,
				data.componentConfig.componentType,
			}
		)

		local signalState
		if FFlagSduiSignalStateNoStaleRead then
			signalState = useCurrentSignalState(computed)
		else
			signalState = SignalsReact.useSignalState(computed)
		end

		if signalState.__isComponentFiltered == true then
			return nil
		end
		return buildWrappedComponent(callback, data, sduiContext, signalState)
	end, compareSduiProps)

	return {
		SduiClientBindingThinWrapper = sduiClientBindingThinWrapper,
		SduiDataBindingWrapper = sduiDataBindingWrapper,
	}
end

return createSduiClientBindingWrappers