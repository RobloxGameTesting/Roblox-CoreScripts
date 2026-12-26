local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths
local Signals = require(parent.Signals)
local tutils = require(parent.tutils)
local dataStatus = require(parent.DataHydration).DataHydrationTypes.DataStatus

local SduiClientBindingBuilder = require(SduiCoreSystem.ClientBinding.SduiClientBindingBuilder)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local PropResultCategory = SduiClientBindingTypes.PropResultCategory
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiPropUtils = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiPropUtils)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local addSduiErrorContextFields = require(SduiCoreSystem.addSduiErrorContextFields)
local SduiLogger = require(SduiCoreSystem.SduiLogger)
local SduiParseHelpers = require(SduiCoreSystem.SduiParseHelpers)
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)

local FFlagSduiArrayMapEmptyWhileHydrationNotReady = require(parent.SharedFlags).FFlagSduiArrayMapEmptyWhileHydrationNotReady

local function buildRepeatedProp(kind: string, data, p, p2, data2, p3, callback)
	local currentComponentType = data2.currentComponentType
	local currentParserName = data2.currentParserName

	if kind == "literal" then
		if typeof(data) ~= "table" then
			error("buildRepeatedProp: propDefinitionValue must be a table for literal type")
		end

		local array = data.array
		if array == nil then
			error("buildRepeatedProp: wrapper message must have 'array' field")
		end
		if typeof(array) ~= "table" then
			error("buildRepeatedProp: array field must be a table/array")
		end

		local tablePropSignalValue = SduiPropUtils.generateTablePropSignalValue(
			array,
			p,
			data2,
			p3,
			p2,
			SduiClientBindingBuilder.buildPropTable,
			callback
		)
		return tablePropSignalValue, PropResultCategory.PropSignal
	elseif kind == "binding_path" then
		local function evaluatePropArray(p4, p5)
			local propTable, v, v2 = SduiClientBindingBuilder.buildPropTable(
				p4,
				p,
				p2,
				data2,
				p3
			)

			return SduiPropUtils.resolveTablePropValue(
				p5,
				propTable,
				v,
				v2,
				p,
				data2,
				p3,
				p2,
				SduiClientBindingBuilder.buildPropTable
			)
		end
		local dynamicBindingPropValue = SduiPropUtils.generateDynamicBindingPropValue(
			data,
			p,
			data2,
			p2,
			evaluatePropArray
		)
		return dynamicBindingPropValue, PropResultCategory.PropSignal
	elseif kind == "array_map" then
		local kind2 = data.kind and data.kind.type
		local value = data.kind and data.kind.value
		local item_hydration_specs = data.item_hydration_specs
		local field_map = data.field_map

		if field_map == nil then
			error("buildRepeatedProp array_map: missing field_map")
		end

		local computed = Signals.createComputed(function(p4)
			local success, result = pcall(function()
				local sourceArray, notReady = SduiPropUtils.resolveSourceArray(
					kind2,
					value,
					p4,
					p,
					p2,
					data2
				)

				if
					FFlagSduiArrayMapEmptyWhileHydrationNotReady
					and sourceArray == nil
					and notReady == dataStatus.NotReady
				then
					return {}
				end

				if sourceArray == nil then
					error("buildRepeatedProp array_map: source array resolved to nil")
				end

				return SduiPropUtils.mapArrayWithFieldMap(
					sourceArray,
					item_hydration_specs or {},
					field_map,
					data2,
					p3,
					p4,
					SduiClientBindingBuilder.buildPropTable
				)
			end)

			if success then
				return { data = result }
			end
			local v = {
				message = `Failed to build array_map: {SduiParseHelpers.stringifyValue(result)}`,
				name = data2.debugName,
				componentType = currentComponentType,
				parserName = currentParserName,
			}
			if FFlagSduiErrorPaths then
				addSduiErrorContextFields(v, data2.errorContext)
			end
			SduiLogger.reportError(
				SduiErrors.SduiErrorType.FailedToParseProp,
				v,
				data2.appPage
			)
			return { data = {} }
		end, tutils.shallowEqual)

		return computed, PropResultCategory.PropSignal
	elseif kind == "conditional" then
		local conditionalPropValue = SduiPropUtils.generateConditionalPropValue(
			data,
			p,
			data2,
			p3,
			p2,
			buildRepeatedProp,
			callback
		)
		return conditionalPropValue, PropResultCategory.PropSignal
	end
	return nil, PropResultCategory.Failed
end

return buildRepeatedProp