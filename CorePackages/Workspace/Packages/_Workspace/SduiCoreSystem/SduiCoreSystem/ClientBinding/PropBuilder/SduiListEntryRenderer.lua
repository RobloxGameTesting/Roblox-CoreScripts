local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths
local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)

local buildInputsForNestedComponent = require(SduiCoreSystem.ClientBinding.PropBuilder.buildInputsForNestedComponent)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local SduiClientBindingBuilder = require(SduiCoreSystem.ClientBinding.SduiClientBindingBuilder)
local SduiPropUtils = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiPropUtils)
local SduiLogger = require(SduiCoreSystem.SduiLogger)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local addSduiErrorContextFields = require(SduiCoreSystem.addSduiErrorContextFields)
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)
local SduiParseHelpers = require(SduiCoreSystem.SduiParseHelpers)
local SduiListEntryNormalizer = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiListEntryNormalizer)

local buildConfigForComponent = SduiClientBindingBuilder.buildConfigForComponent

local SduiDeferredItemStub = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiDeferredItemStub)

local v = {}

local function captureErrorContext(data)
	return {
		name = data.debugName,
		nodeContext = if FFlagSduiErrorPaths then data.errorContext else nil,
		componentType = data.currentComponentType,
		parserName = data.currentParserName,
		appPage = data.appPage,
	}
end

local function unwrapEntryData(value)
	if typeof(value) ~= "table" then
		return { value = value }
	end
	local input_data = value.input_data
	if input_data and input_data.kind and input_data.kind.value then
		local result = {}
		if typeof(input_data.kind.value) == "table" then
			for k, v in input_data.kind.value do
				result[k] = v
			end
		end
		return result
	end
	return table.clone(value)
end

local function fillInputs(p, inputs, callback, p2, p3, p4, data)
	if inputs == nil then
		return
	end
	local success, result = pcall(function()
		buildInputsForNestedComponent(callback, inputs, p2, p3, p, p4)
	end)
	if not success then
		local v = {
			message = `Failed to build inputs for ComponentList item: {SduiParseHelpers.stringifyValue(result)}`,
			name = data.name,
			componentType = data.componentType,
			parserName = data.parserName,
		}
		if FFlagSduiErrorPaths then
			addSduiErrorContextFields(v, data.nodeContext)
		end
		SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToParseProp, v, data.appPage)
	end
end

local function createInputSlicer(callback, p, p2, data, callback2)
	local function rawSlice(data2, flag: boolean)
		if data2.sourceMode == "literal" then
			if flag then
				return callback
			end

			return function(p3)
				local v = {}
				fillInputs(
					v,
					data2.inputs,
					callback,
					p,
					p3,
					p2,
					data
				)
				return v
			end
		end

		local item = data2.item
		if flag then
			return function(p)
				return Cryo.Dictionary.join(callback(p), if typeof(item) == "table" then item else v)
			end
		end

		return function(p3)
			local unwrappedEntryData = unwrapEntryData(item)
			fillInputs(
				unwrappedEntryData,
				data2.inputs,
				callback,
				p,
				p3,
				p2,
				data
			)
			return unwrappedEntryData
		end
	end

	if callback2 == nil then
		return rawSlice
	end
	return function(data, p)
		local fn = rawSlice(data, p)
		return function(p)
			local result = callback2(data)
			if result == nil then
				return fn(p)
			end

			return Cryo.Dictionary.join(fn(p), result)
		end
	end
end

local function buildEntryConfigs(items, callback, dict, p, data, p2, p3, p4, flag: boolean?, callback2)
	local result = {}
	local keys = {}
	local flag2 = callback2 ~= nil

	for key, item in items do
		if dict and dict[key] then
			local entry = dict[key]
			if SduiPropUtils.isComponentVisible(entry, p4) then
				if flag2 then
					local result2 = callback2(item, p4)
					if result2 ~= nil then
						for k, v in result2 do
							entry[k] = v
						end
					end
				end
				table.insert(result, entry)
				table.insert(keys, key)
			end
		elseif item.template == nil then
			local v = {
				message = `No template found for ComponentList item (identifier: {item.identifier or tostring(key)})`,
				name = data.name,
				componentType = data.componentType,
				parserName = data.parserName,
			}
			if FFlagSduiErrorPaths then
				addSduiErrorContextFields(v, data.nodeContext)
			end
			SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToParseProp, v, data.appPage)
		else
			local result2 = callback(item, item.isInline)

			local v = if item.isInline then p3 else nil

			if
				flag
				and (
					not item.template
					or not item.template.kind
					or not item.template.kind.value
					or not item.template.kind.value.shared
					or item.template.kind.value.shared.is_component_filtered == nil
				)
			then
				local stub = SduiDeferredItemStub.makeStub(
					item.template,
					result2,
					p,
					p2,
					v,
					data,
					if FFlagSduiErrorPaths then item.robloxComponent else nil,
					if FFlagSduiErrorPaths then item.identifier else nil
				)
				if flag2 then
					local result3 = callback2(item, p4)
					if result3 ~= nil then
						for k, v2 in result3 do
							stub[k] = v2
						end
					end
				end
				table.insert(result, stub)
				table.insert(keys, key)
			else
				local configForComponent = buildConfigForComponent(
					item.template,
					result2,
					p,
					p2,
					nil,
					v,
					nil,
					if FFlagSduiErrorPaths then item.robloxComponent else nil,
					if FFlagSduiErrorPaths then item.identifier else nil
				)
				if configForComponent and SduiPropUtils.isComponentVisible(configForComponent, p4) then
					if flag2 then
						local result3 = callback2(item, p4)
						if result3 ~= nil then
							for k, v2 in result3 do
								configForComponent[k] = v2
							end
						end
					end
					table.insert(result, configForComponent)
					table.insert(keys, key)
				end
			end
		end
	end

	return result, keys
end

return {
	captureErrorContext = captureErrorContext,
	createInputSlicer = createInputSlicer,
	buildEntryConfigs = buildEntryConfigs,
}