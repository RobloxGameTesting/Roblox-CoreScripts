local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths
local Cryo = require(parent.Cryo)
local ServiceContractsProto = require(parent.ServiceContractsProto)
local Signals = require(parent.Signals)

local buildInputsForNestedComponent = require(SduiCoreSystem.ClientBinding.PropBuilder.buildInputsForNestedComponent)
local buildComponentList = require(SduiCoreSystem.ClientBinding.PropBuilder.buildComponentList)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local SduiClientBindingBuilder = require(SduiCoreSystem.ClientBinding.SduiClientBindingBuilder)
local buildConfigForComponent = SduiClientBindingBuilder.buildConfigForComponent
local SduiDataBindingContentType = require(SduiCoreSystem.ClientBinding.SduiDataBindingContentType)
local PropResultCategory = SduiClientBindingTypes.PropResultCategory
local SduiPropUtils = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiPropUtils)
local splitDottedPath = require(SduiCoreSystem.ClientBinding.splitDottedPath)
local SduiLogger = require(SduiCoreSystem.SduiLogger)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local addSduiErrorContextFields = require(SduiCoreSystem.addSduiErrorContextFields)
local SduiParseHelpers = require(SduiCoreSystem.SduiParseHelpers)
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)

local v = {}

local function buildItemList(
	templateFromData,
	items,
	inputs,
	callback,
	data,
	p,
	itemList,
	p2,
	p3,
	has_inline_component: boolean?,
	roblox_component: string?
)
	local itemList2 = {}
	for k, item in items do
		local roblox_component2 = if FFlagSduiErrorPaths then roblox_component else nil
		local v2, v3

		if item and item.inline_component ~= nil then
			v2 = item.inline_component
			v3 = true
			if FFlagSduiErrorPaths then
				roblox_component2 = nil
			end
		elseif item and item.roblox_component and item.roblox_component ~= "" then
			if FFlagSduiErrorPaths then
				v2 = data.getTemplateForRobloxComponent(item.roblox_component)
				roblox_component2 = if v2 then item.roblox_component else roblox_component
				v2 = v2 or templateFromData
			else
				v2 = data.getTemplateForRobloxComponent(item.roblox_component) or templateFromData
			end

			v3 = false
		else
			v2 = templateFromData
			v3 = has_inline_component == true
		end

		if itemList and itemList[k] then
			local item2 = itemList[k]
			if SduiPropUtils.isComponentVisible(item2, p3) then
				table.insert(itemList2, item2)
			end
		else
			local computed = Signals.createComputed(function(p)
				if v3 then
					return Cryo.Dictionary.join(callback(p), item or v)
				end

				local v4

				if inputs then
					v4 = table.clone(item)
					local success, result = pcall(function()
						buildInputsForNestedComponent(
							callback,
							inputs,
							p2,
							p,
							v4,
							data
						)
					end)
					if not success then
						local v5 = {
							message = `Failed to build inputs for nested component in list: {SduiParseHelpers.stringifyValue(
								result
							)}`,
							name = data.debugName,
							componentType = data.currentComponentType,
							parserName = data.currentParserName,
						}
						if FFlagSduiErrorPaths then
							addSduiErrorContextFields(v5, data.errorContext)
						end
						SduiLogger.reportError(
							SduiErrors.SduiErrorType.FailedToParseProp,
							v5,
							data.appPage
						)
					end
				else
					v4 = item
				end
				return v4
			end)

			local configForComponent = buildConfigForComponent(
				v2,
				computed,
				data,
				p,
				nil,
				if v3 then p2 else nil,
				nil,
				if FFlagSduiErrorPaths then roblox_component2 else nil,
				if FFlagSduiErrorPaths and typeof(item) == "table" then item.identifier else nil
			)

			if configForComponent and SduiPropUtils.isComponentVisible(configForComponent, p3) then
				table.insert(itemList2, configForComponent)
			end
		end
	end

	return itemList2
end

local function buildOrderedTemplateDataList(data, p, callback, data2, p2)
	local entry_map_path = data.entry_map_path
	local entry_order = data.entry_order
	local template_data_map = data.template_data_map

	if entry_order == nil then
		error("Missing entry_order in ordered_template_data")
	end
	if template_data_map == nil or typeof(template_data_map) ~= "table" then
		error("Missing or invalid template_data_map in ordered_template_data")
	end

	local v = if entry_map_path and entry_map_path ~= "" then splitDottedPath(entry_map_path) else nil

	local kind = if entry_order then entry_order.kind else nil
	local v2 = if kind and kind.type == "binding_path" then splitDottedPath(kind.value) else nil

	local computed = Signals.createComputed(function(p3)
		local success, result = pcall(function()
			local v3
			if v2 then
				v3 = SduiPropUtils.resolveBindingPathValue(
					p3,
					v2,
					p,
					callback,
					nil,
					nil,
					data2
				)
			elseif kind and kind.type == "literal" then
				v3 = kind.value and kind.value.items
			end
			if v3 == nil then
				error("entry_order resolved to nil in ordered_template_data")
			end

			local bindingPathValue
			if v then
				bindingPathValue = SduiPropUtils.resolveBindingPathValue(
					p3,
					v,
					p,
					callback,
					nil,
					nil,
					data2
				)
			end

			local result = {}
			for _, value in v3 do
				local v4 = if typeof(value) == "table" then value.identifier else value
				if v4 == nil or v4 == "" then
					continue
				end

				local entry = template_data_map[v4]
				local v5 = if bindingPathValue then bindingPathValue[v4] else nil

				local inline_component = if entry then entry.inline_component else nil

				local roblox_component = if v5 and v5.roblox_component and v5.roblox_component ~= ""
					then v5.roblox_component
					elseif entry and entry.roblox_component then entry.roblox_component
					else nil

				if roblox_component == nil and inline_component == nil then
					local message = `No roblox_component or inline_component for identifier "{v4}" in ordered_template_data (not in template_data_map or feed entry)`
					local v6 = {
						message = message,
						name = data2.debugName,
						componentType = data2.currentComponentType,
						parserName = data2.currentParserName,
					}
					if FFlagSduiErrorPaths then
						addSduiErrorContextFields(v6, data2.errorContext)
					end
					SduiLogger.reportError(
						SduiErrors.SduiErrorType.UnknownTemplateDataIdentifier,
						v6,
						data2.appPage
					)
				else
					local success, result2 = pcall(function()
						local template = SduiPropUtils.resolveTemplate(roblox_component, inline_component, data2)

						local flag = inline_component ~= nil
						local inputs = if entry then entry.inputs else nil
						local computed = Signals.createComputed(function(p4)
							local clone

							if flag then
								clone = table.clone(callback(p4))
							else
								clone = {}
								if inputs then
									buildInputsForNestedComponent(
										callback,
										inputs,
										p,
										p4,
										clone,
										data2
									)
								end
							end

							if v5 then
								local value
								if v5.input_data and v5.input_data.kind and v5.input_data.kind.value then
									value = v5.input_data.kind.value
								end

								if typeof(value) == "table" then
									for k, v in value do
										clone[k] = v
									end
								end
							end

							return clone
						end)

						return buildConfigForComponent(
							template,
							computed,
							data2,
							p2,
							nil,
							if flag then p else nil,
							nil,
							if FFlagSduiErrorPaths and not flag then roblox_component else nil,
							if FFlagSduiErrorPaths then v4 else nil
						)
					end)

					if not success then
						local stringifyValue = SduiParseHelpers.stringifyValue(result2)
						local v6 = {
							message = `Failed to build ordered_template_data entry for identifier {v4}: {stringifyValue}`,
							name = data2.debugName,
							componentType = data2.currentComponentType,
							parserName = data2.currentParserName,
						}
						if FFlagSduiErrorPaths then
							addSduiErrorContextFields(v6, data2.errorContext)
						end
						SduiLogger.reportError(
							SduiErrors.SduiErrorType.FailedToParseProp,
							v6,
							data2.appPage
						)
					elseif result2 and SduiPropUtils.isComponentVisible(result2, p3) then
						table.insert(result, result2)
					end
				end
			end
			return result
		end)

		if not success then
			local stringifyValue = SduiParseHelpers.stringifyValue(result)
			local v3 = {
				message = `Failed to build ordered_template_data component list: {stringifyValue}`,
				name = data2.debugName,
				componentType = data2.currentComponentType,
				parserName = data2.currentParserName,
			}
			if FFlagSduiErrorPaths then
				addSduiErrorContextFields(v3, data2.errorContext)
			end
			SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToParseProp, v3, data2.appPage)
			return { data = {} }
		end
		return { data = result }
	end)

	return computed, PropResultCategory.PropSignal
end

local function buildLazyNestedComponentListProp(kind: string, data, p, callback, data2, p2)
	local currentComponentType = data2.currentComponentType
	local currentParserName = data2.currentParserName

	if kind == "array_map" then
		local templateFromData = SduiPropUtils.resolveTemplateFromData(data, data2)
		local binding_path = data.binding_path
		if binding_path == nil or binding_path == "" then
			error(`No bindingPath specified for roblox_component {data.roblox_component}`)
		end

		local has_inline_component = data.inline_component ~= nil

		local itemList
		local dynamicBindingPropValue = SduiPropUtils.generateDynamicBindingPropValue(
			binding_path,
			p,
			data2,
			callback,
			function(items, p3)
				itemList = buildItemList(
					templateFromData,
					items,
					data.inputs,
					callback,
					data2,
					p2,
					itemList,
					p,
					p3,
					has_inline_component,
					if FFlagSduiErrorPaths and not has_inline_component then data.roblox_component else nil
				)
				return itemList
			end
		)
		return dynamicBindingPropValue, PropResultCategory.PropSignal
	elseif kind == "item_list" then
		if typeof(data) ~= "table" then
			error(`Missing or invalid templateDataList {typeof(data)}`)
		end

		local items = data.items
		if typeof(items) ~= "table" then
			error(`Missing or invalid templateDataList.items {typeof(data)}`)
		end

		local computed = Signals.createComputed(function(p3)
			local success, result = pcall(function()
				local configForComponents = {}

				for _, item in items do
					local templateFromData = SduiPropUtils.resolveTemplateFromData(item, data2)

					local has_inline_component = item.inline_component ~= nil
					local inputs = item.inputs

					local v = if has_inline_component
						then callback
						else Signals.createComputed(function(p4)
							local v = {}
							if inputs then
								local success, result = pcall(function()
									buildInputsForNestedComponent(
										callback,
										inputs,
										p,
										p4,
										v,
										data2
									)
								end)
								if not success then
									local stringifyValue = SduiParseHelpers.stringifyValue(result)
									local v2 = {
										message = `Failed to build inputs for nested component in item_list: {stringifyValue}`,
										name = data2.debugName,
										componentType = currentComponentType,
										parserName = currentParserName,
									}
									if FFlagSduiErrorPaths then
										addSduiErrorContextFields(v2, data2.errorContext)
									end
									SduiLogger.reportError(
										SduiErrors.SduiErrorType.FailedToParseProp,
										v2,
										data2.appPage
									)
								end
							end
							return v
						end)

					local configForComponent = buildConfigForComponent(
						templateFromData,
						v,
						data2,
						p2,
						nil,
						if has_inline_component then p else nil,
						nil,
						if FFlagSduiErrorPaths and not has_inline_component then item.roblox_component else nil
					)
					if configForComponent and SduiPropUtils.isComponentVisible(configForComponent, p3) then
						table.insert(configForComponents, configForComponent)
					end
				end

				return configForComponents
			end)

			if not success then
				local stringifyValue = SduiParseHelpers.stringifyValue(result)
				local v = {
					message = `Failed to build item_list component list: {stringifyValue}`,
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
			end
			return { data = result }
		end)

		return computed, PropResultCategory.PropSignal
	elseif kind == "ordered_template_data" then
		return buildOrderedTemplateDataList(data, p, callback, data2, p2)
	elseif kind == "conditional" then
		local conditionalPropValue = SduiPropUtils.generateConditionalPropValue(
			data,
			p,
			data2,
			p2,
			callback,
			buildLazyNestedComponentListProp
		)
		return conditionalPropValue, PropResultCategory.PropSignal
	elseif kind == "component_list" then
		return buildComponentList(
			kind,
			data,
			p,
			callback,
			data2,
			p2
		)
	end
	error(`Could not build prop. Unknown propDefinitionType: {kind}`)
end
return buildLazyNestedComponentListProp