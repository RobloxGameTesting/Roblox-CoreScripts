local HttpService = game:GetService("HttpService")
local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local SduiCoreSystem = require(parent.SduiCoreSystem)

local getProtoVariableMapper = SduiCoreSystem.getProtoVariableMapper

local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)

local FFlagSduiHydrationDataCamelCasePropertyKeys = require(parent.SharedFlags).FFlagSduiHydrationDataCamelCasePropertyKeys
local FFlagSduiPageListContent = require(parent.SharedFlags).FFlagSduiPageListContent
local FFlagSduiSandboxContentInputData = require(parent.SharedFlags).FFlagSduiSandboxContentInputData

local function decodeProto(p, str)
	local v = if typeof(str) == "string" then buffer.fromstring(str) else str

	return p.decode(v)
end

local function decodeProtobufJson(value, p)
	local json = if typeof(p) == "buffer" then buffer.tostring(p) else p
	return value.jsonDecode(HttpService:JSONDecode(json))
end

local function makeProtoResponseDecoder(p)
	return function(str)
		return decodeProto(p, str)
	end
end

local function makeProtobufJsonResponseDecoder(value)
	return function(p)
		return decodeProtobufJson(value, p)
	end
end

local function camelCaseKeysDeep(value)
	if type(value) ~= "table" then
		return value
	end
	local camelCaseKeys = getProtoVariableMapper().camelCaseKeys(value)
	for k, camelCaseKey in camelCaseKeys do
		camelCaseKeys[k] = camelCaseKeysDeep(camelCaseKey)
	end
	return camelCaseKeys
end

local function parseListContentPropNames(listContent)
	local protoVariableMapper = getProtoVariableMapper()
	local function map(prop: string?) -- 4 equivalent calls inferred from this helper
		return if prop ~= nil then protoVariableMapper.mapPropName(prop) else nil
	end
	return {
		itemsProp = map(listContent.itemsProp), -- inferred equivalent call
		itemGapProp = map(listContent.itemGapProp), -- inferred equivalent call
		gapAfterFirstItemProp = map(listContent.gapAfterFirstItemProp), -- inferred equivalent call
		samePoolItemGapProp = map(listContent.samePoolItemGapProp), -- inferred equivalent call
	}
end

local function parseSurfacing(surfacing)
	if not surfacing or not surfacing.kind then
		return nil
	end
	local kind = surfacing.kind
	if kind.type == nil or kind.value == nil then
		return nil
	end
	local protoVariableMapper = getProtoVariableMapper()
	if FFlagSduiPageListContent then
		local v = { [protoVariableMapper.mapPropName(kind.type)] = camelCaseKeysDeep(kind.value) }
		local fullPage = v.fullPage
		if fullPage ~= nil and fullPage.listContent ~= nil then
			fullPage.listContent = parseListContentPropNames(fullPage.listContent)
		end
		return v
	end
	return { [protoVariableMapper.mapPropName(kind.type)] = protoVariableMapper.camelCaseKeys(kind.value) }
end

local unwrapSandboxStruct

local function unwrapSandboxValue(field)
	if typeof(field) ~= "table" or typeof(field.kind) ~= "table" then
		return field
	end

	local kind = field.kind
	if kind.type == "null_value" then
		return nil
	elseif kind.type == "struct_value" then
		return unwrapSandboxStruct(kind.value)
	elseif kind.type == "list_value" then
		local unwrappedSandboxValues = {}
		local values
		if typeof(kind.value) == "table" and typeof(kind.value.values) == "table" then
			values = kind.value.values
		else
			values = {}
		end
		for k, value in values do
			unwrappedSandboxValues[k] = unwrapSandboxValue(value)
		end
		return unwrappedSandboxValues
	end
	return kind.value
end

function unwrapSandboxStruct(value)
	if typeof(value) ~= "table" or typeof(value.fields) ~= "table" then
		return value
	end

	local unwrappedSandboxValues = {}
	for k, field in value.fields do
		unwrappedSandboxValues[k] = unwrapSandboxValue(field)
	end
	return unwrappedSandboxValues
end

local function parsePageEntriesFromResponse(p)
	local pageEntriesFromResponse = {}
	if p.page_entries then
		for _, page_entry in p.page_entries do
			local roblox_component = page_entry.page_entry.roblox_component
			local componentInputData = page_entry.input_data
				and page_entry.input_data.kind
				and page_entry.input_data.kind.value
			if FFlagSduiSandboxContentInputData then
				local kind = page_entry.input_data and page_entry.input_data.kind
				if kind and kind.type == "sandbox_content" then
					componentInputData = unwrapSandboxStruct(kind.value)
				end
			end
			local identifier = page_entry.page_entry.identifier
			local title = page_entry.page_entry.title
			local category = page_entry.page_entry.category
			table.insert(pageEntriesFromResponse, {
				robloxComponentType = roblox_component,
				identifier = if identifier ~= "" then identifier else nil,
				componentInputData = componentInputData,
				title = title,
				category = if category ~= nil and category ~= "" then category else nil,
				surfacing = parseSurfacing(page_entry.page_entry.surfacing),
			})
		end
	end

	return pageEntriesFromResponse
end

local function parseHydrationDataFromResponse(p)
	local hydration_data = p.hydration_data
	if hydration_data then
		for _, v in hydration_data do
			for _, v2 in v do
				if FFlagSduiHydrationDataCamelCasePropertyKeys then
					local dict = {}
					for k, v3 in v2 do
						local mappedPropName = getProtoVariableMapper().mapPropName(k)
						dict[mappedPropName] = v3
					end
					for k, v3 in dict do
						v2[k] = v3
					end
				else
					for k, v3 in v2 do
						local mappedPropName = getProtoVariableMapper().mapPropName(k)
						v2[mappedPropName] = v3
					end
				end
			end
		end
		local protoVariableMapper = getProtoVariableMapper()
		local dict = {}
		for k, v in hydration_data do
			if v then
				local mappedPropName = protoVariableMapper.mapPropName(k)
				dict[mappedPropName] = v
			end
		end
		for k, v in dict do
			hydration_data[k] = v
		end
	end
	return hydration_data
end

local function parseLocalizedLiteralsFromResponse(p)
	if p.localized_literals then
		return p.localized_literals
	end
	return nil
end

local function parseTemplateEntriesFromResponse(p, flag: boolean?)
	local templates = {}
	local templatesByRoblox_component = {}
	local result = {}
	if p.templates then
		for k, template in p.templates do
			templatesByRoblox_component[template.roblox_component] = template.template
			if flag then
				result[template.roblox_component] = k
			end
			templates[k] = template.template
		end
	end
	return templates, templatesByRoblox_component, result
end

return {
	decodeProto = decodeProto,
	decodeProtobufJson = decodeProtobufJson,
	makeProtoResponseDecoder = makeProtoResponseDecoder,
	makeProtobufJsonResponseDecoder = makeProtobufJsonResponseDecoder,
	parsePageEntriesFromResponse = parsePageEntriesFromResponse,
	parseHydrationDataFromResponse = parseHydrationDataFromResponse,
	parseLocalizedLiteralsFromResponse = parseLocalizedLiteralsFromResponse,
	parseTemplateEntriesFromResponse = parseTemplateEntriesFromResponse,
}