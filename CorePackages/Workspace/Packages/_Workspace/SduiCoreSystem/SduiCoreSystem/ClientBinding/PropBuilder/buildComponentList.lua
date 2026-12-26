local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths
local Signals = require(parent.Signals)

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local SduiPropUtils = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiPropUtils)
local SduiLogger = require(SduiCoreSystem.SduiLogger)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local addSduiErrorContextFields = require(SduiCoreSystem.addSduiErrorContextFields)
local SduiParseHelpers = require(SduiCoreSystem.SduiParseHelpers)
local SduiListEntryNormalizer = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiListEntryNormalizer)
local SduiListEntrySorter = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiListEntrySorter)
local SduiListEntryRenderer = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiListEntryRenderer)
local SduiPoolEntryHelpers = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiPoolEntryHelpers)
local SduiPoolStoreTypes = require(SduiCoreSystem.ClientBinding.SduiPoolStoreTypes)
local FFlagSduiPerSectionPoolSizing = require(parent.SharedFlags).FFlagSduiPerSectionPoolSizing

local FFlagSduiComponentListReuseByEntryIndex = require(SduiCoreSystem.ClientBinding.PropBuilder.FFlagSduiComponentListReuseByEntryIndex)

local PropResultCategory = SduiClientBindingTypes.PropResultCategory

local function canSorterReorder(items, ordered_identifiers): boolean -- 1 equivalent call inferred from this helper
	if ordered_identifiers ~= nil then
		return true
	end
	for _, item in items do
		if item.sortRankProp ~= nil then
			return true
		end
	end
	return false
end

local function buildItemsFromEntries(
	p,
	ordered_identifiers,
	p2,
	callback,
	p3,
	data,
	captureErrorContext,
	p4,
	p5,
	defer_item_build: boolean?,
	callback2,
	p6
)
	if p2 ~= nil and canSorterReorder(p, ordered_identifiers) then -- inferred equivalent call
		p2 = nil
	end
	p = SduiListEntrySorter.applyOrder(
		p,
		ordered_identifiers,
		p5,
		p3,
		callback,
		data,
		p4
	)
	local inputSlicer
	local entryConfigExtrasFn
	local poolSections = SduiPoolEntryHelpers.computePoolSections(
		p,
		if FFlagSduiPerSectionPoolSizing then p6 else nil
	)
	if callback2 ~= nil or SduiPoolEntryHelpers.sectionsHaveMultiRow(poolSections) then
		local v = if callback2 ~= nil then callback2(p5) else nil
		local poolEntryFns = SduiPoolEntryHelpers.createPoolEntryFns(
			poolSections,
			callback,
			p3,
			data,
			captureErrorContext,
			v,
			p6
		)
		inputSlicer = poolEntryFns.inputSlicer
		entryConfigExtrasFn = poolEntryFns.entryConfigExtrasFn
	end
	if inputSlicer == nil then
		inputSlicer = SduiListEntryRenderer.createInputSlicer(
			callback,
			p3,
			data,
			captureErrorContext
		)
	end
	return SduiListEntryRenderer.buildEntryConfigs(
		p,
		inputSlicer,
		p2,
		data,
		captureErrorContext,
		p4,
		p3,
		p5,
		defer_item_build,
		entryConfigExtrasFn
	)
end

local function buildComponentList(_: string, data, p, callback, data2, p2)
	local source = data and data.source
	local default_item = data and data.default_item
	local ordered_identifiers = data and data.ordered_identifiers
	local item_overrides = data and data.item_overrides
	local defer_item_build = data and data.defer_item_build

	if source == nil then
		local v = {
			message = "ComponentList missing source",
			name = data2.debugName,
			componentType = data2.currentComponentType,
			parserName = data2.currentParserName,
		}
		if FFlagSduiErrorPaths then
			addSduiErrorContextFields(v, data2.errorContext)
		end
		SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToParseProp, v, data2.appPage)
		return function()
			return { data = {} }
		end, PropResultCategory.PropSignal
	end

	local kind = source.type
	local value = source.value

	local captureErrorContext = SduiListEntryRenderer.captureErrorContext(data2)

	local pool_config = data and data.pool_config
	local poolDataGetter = SduiPoolEntryHelpers.resolvePoolDataGetter(
		pool_config and pool_config.pool_path,
		p,
		data2,
		callback
	)

	local poolEntryConfigs = SduiPoolEntryHelpers.buildPoolEntryConfigs(pool_config)

	if kind == "binding_path" then
		local v
		local dynamicBindingPropValue = SduiPropUtils.generateDynamicBindingPropValue(
			value,
			p,
			data2,
			callback,
			function(p3, p4)
				local boundData = SduiListEntryNormalizer.normalizeBoundData(
					p3,
					default_item,
					item_overrides,
					data2
				)
				local itemsFromEntries, keys = buildItemsFromEntries(
					boundData,
					ordered_identifiers,
					v,
					callback,
					p,
					data2,
					captureErrorContext,
					p2,
					p4,
					defer_item_build,
					poolDataGetter,
					poolEntryConfigs
				)
				if FFlagSduiComponentListReuseByEntryIndex then
					local itemsFromEntries2 = {}
					for k, key in keys do
						itemsFromEntries2[key] = itemsFromEntries[k]
					end
					v = itemsFromEntries2
				else
					v = itemsFromEntries
				end
				return itemsFromEntries
			end
		)
		return dynamicBindingPropValue, PropResultCategory.PropSignal
	elseif kind == "literal" then
		local items = value and value.items
		if items == nil then
			return function()
				return { data = {} }
			end, PropResultCategory.PropSignal
		end

		local function fn(p3)
			local success, result = pcall(function()
				local literalItems = SduiListEntryNormalizer.normalizeLiteralItems(items, default_item, data2)

				local itemsFromEntries = buildItemsFromEntries(
					literalItems,
					ordered_identifiers,
					nil,
					callback,
					p,
					data2,
					captureErrorContext,
					p2,
					p3,
					defer_item_build,
					poolDataGetter,
					poolEntryConfigs
				)
				return itemsFromEntries
			end)
			if not success then
				local v = {
					message = `Failed to build ComponentList from literal source: {SduiParseHelpers.stringifyValue(
						result
					)}`,
					name = captureErrorContext.name,
					componentType = captureErrorContext.componentType,
					parserName = captureErrorContext.parserName,
				}
				if FFlagSduiErrorPaths then
					addSduiErrorContextFields(v, captureErrorContext.nodeContext)
				end
				SduiLogger.reportError(
					SduiErrors.SduiErrorType.FailedToParseProp,
					v,
					captureErrorContext.appPage
				)
				return { data = {} }
			end
			return { data = result }
		end
		return fn, PropResultCategory.PropSignal
	elseif kind == "pool" then
		local computed = Signals.createComputed(function(p3)
			local success, result = pcall(function()
				local v = callback(p3) or {}
				local section = v._section
				if typeof(section) ~= "table" then
					return {}
				end
				local cells = section.cells
				if typeof(cells) ~= "function" then
					return {}
				end
				local cells2 = cells(p3)
				if #cells2 == 0 then
					return {}
				end

				local list = {}
				local list2 = table.create(#cells2, 0)
				for k, cell in cells2 do
					if cell.item ~= nil then
						table.insert(list, cell.item)
						list2[k] = #list
					end
				end

				local boundData = SduiListEntryNormalizer.normalizeBoundData(list, default_item, item_overrides, data2)
				local itemsFromEntries, keys = buildItemsFromEntries(
					boundData,
					ordered_identifiers,
					nil,
					callback,
					p,
					data2,
					captureErrorContext,
					p2,
					p3,
					defer_item_build,
					nil,
					nil
				)

				if #itemsFromEntries ~= #list then
					local v2 = {
						message = `Pool-backed ComponentList dropped {#list - #itemsFromEntries} of {#list} items;`
							.. " pool templates must resolve to valid templates and must not use is_component_filtered",
						name = captureErrorContext.name,
						componentType = captureErrorContext.componentType,
						parserName = captureErrorContext.parserName,
					}
					if FFlagSduiErrorPaths then
						addSduiErrorContextFields(v2, captureErrorContext.nodeContext)
					end
					SduiLogger.reportError(
						SduiErrors.SduiErrorType.FailedToParseProp,
						v2,
						captureErrorContext.appPage
					)
				end

				local itemsFromEntries2 = {}
				for k, key in keys do
					itemsFromEntries2[key] = itemsFromEntries[k]
				end

				local result = {}
				for k, cell in cells2 do
					local item = list2[k]
					if item == 0 then
						table.insert(result, { isBlank = true })
					else
						local itemsFromEntry = itemsFromEntries2[item]
						if itemsFromEntry ~= nil then
							itemsFromEntry.realIndex = cell.realIndex
							itemsFromEntry.spanOverride = cell.spanOverride
							table.insert(result, itemsFromEntry)
						end
					end
				end
				return result
			end)
			if not success then
				local v = {
					message = `Failed to build ComponentList from pool source: {SduiParseHelpers.stringifyValue(
						result
					)}`,
					name = captureErrorContext.name,
					componentType = captureErrorContext.componentType,
					parserName = captureErrorContext.parserName,
				}
				if FFlagSduiErrorPaths then
					addSduiErrorContextFields(v, captureErrorContext.nodeContext)
				end
				SduiLogger.reportError(
					SduiErrors.SduiErrorType.FailedToParseProp,
					v,
					captureErrorContext.appPage
				)
				return { data = {} }
			end
			return { data = result }
		end)
		return computed, PropResultCategory.PropSignal
	end
	error(`Unknown ComponentList source kind: {kind}`)
end

return buildComponentList