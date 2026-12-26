local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local ServiceContractsProto = require(parent.ServiceContractsProto)

local SduiActionType = require(SduiCoreSystem.SduiActionType)
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)
local SduiDataBindingContentType = require(SduiCoreSystem.ClientBinding.SduiDataBindingContentType)
local snakeToCamel = require(SduiCoreSystem.ClientBinding.SduiDataBinderTransformUtils).snakeToCamel

local dict = {
	AUTOMATIC_SIZE_XY = "XY",
	SIZE_CONSTRAINT_RELATIVE_XY = "RelativeXY",
	SIZE_CONSTRAINT_RELATIVE_XX = "RelativeXX",
	SIZE_CONSTRAINT_RELATIVE_YY = "RelativeYY",
}
local dict2 = {}

local function convertToLuaEnum(text, p: string, flag: boolean?)
	local result = string.match(text, "^" .. p .. "(.*)")
	if not result then
		return text
	end

	local text2 = result:lower()
		:gsub("_(%l)", function(text)
			return text:upper()
		end)

	if flag then
		return text2:gsub("^%l", string.upper)
	end
	return text2
end

local function mapProtoEnumFormatToLua(text, p: string, flag: boolean?) -- 4 equivalent calls inferred from this helper
	local v = dict[text]
	if not v then
		v = convertToLuaEnum(text, p, flag)
		dict[text] = v
	end
	return v
end

local function mapLuaEnumFormatToProto(text: string, p: string, p2)
	local text2 = p .. text
	local entry = dict2[text2]
	if entry == false then
		return nil
	end
	if entry ~= nil then
		return entry
	end

	local text3 = p .. string.upper((text:gsub("(%l)(%u)", "%1_%2")))
	local result = p2.fromName(text3)
	dict2[text2] = result or false
	return result
end

local function mapProtoEngineEnumToLua(text: string, p: string, callback)
	if text == nil then
		return nil
	end
	local result = mapProtoEnumFormatToLua(text, p, true) -- inferred equivalent call
	if result then
		return callback(result)
	end
	return nil
end

local function mapUiComponentTypeToLua(text)
	if text == nil then
		return nil
	end
	local key = mapProtoEnumFormatToLua(text, "UI_COMPONENT_TYPE_", true) -- inferred equivalent call
	if SduiComponentType[key] then
		return SduiComponentType[key]
	end
	return nil
end

local function mapActionTypeToLua(text)
	if text == nil then
		return nil
	end
	local key = mapProtoEnumFormatToLua(text, "ACTION_TYPE_", true) -- inferred equivalent call
	if SduiActionType[key] then
		return SduiActionType[key]
	end
	return nil
end

local function mapHydrationContentTypeToLua(text)
	if text == nil then
		return nil
	end
	local key = mapProtoEnumFormatToLua(text, "HYDRATION_CONTENT_TYPE_", false) -- inferred equivalent call
	if SduiDataBindingContentType[key] then
		return SduiDataBindingContentType[key]
	end
	return nil
end

local function mapPropName(value) -- 1 equivalent call inferred from this helper
	if value == nil then
		return nil
	end
	if typeof(value) == "number" then
		return value
	end
	local v = dict[value]
	if not v then
		v = snakeToCamel(value)
		dict[value] = v
	end
	return v
end

local function camelCaseKeys(items)
	if type(items) ~= "table" then
		return items
	end
	local result = {}
	for k, item in items do
		local key = if type(k) == "string" then mapPropName(k) else k -- inferred equivalent call
		result[key] = item
	end
	return result
end

return {
	mapProtoEnumFormatToLua = mapProtoEnumFormatToLua,
	mapLuaEnumFormatToProto = mapLuaEnumFormatToProto,
	mapUiComponentTypeToLua = mapUiComponentTypeToLua,
	mapHydrationContentTypeToLua = mapHydrationContentTypeToLua,
	mapActionTypeToLua = mapActionTypeToLua,
	mapPropName = mapPropName,
	camelCaseKeys = camelCaseKeys,
	mapProtoEngineEnumToLua = mapProtoEngineEnumToLua,
}