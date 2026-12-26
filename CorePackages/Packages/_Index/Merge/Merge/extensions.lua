-- 3 of 3 functions are the same as in Merge 0.3.2 (Roblox, MIT) and take their names from there

local Packages = script.Parent.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local exports = {}
local graphqlModule = require(Packages.GraphQL)

local graphqlToolsUtilsModule = require(Packages.Utils)

local mergeDeep = graphqlToolsUtilsModule.mergeDeep

exports.extractExtensionsFromSchema = require(Packages.Utils).extractExtensionsFromSchema

function exports.mergeExtensions(p)
	return mergeDeep(p)
end

local function applyExtensionObject(obj_, extensions)
	if not obj_ then
		return
	end

	obj_.extensions = mergeDeep({
		Boolean.toJSBoolean(obj_.extensions) and obj_.extensions or {},
		Boolean.toJSBoolean(extensions) and extensions or {},
	})
end
function exports.applyExtensions(schema, extensions)
	applyExtensionObject(schema, extensions.schemaExtensions)
	for _, ref in Object.entries(Boolean.toJSBoolean(extensions.types) and extensions.types or {}) do
		local typeName = ref[1]
		local data = ref[2]

		local type_ = schema:getType(typeName)
		if Boolean.toJSBoolean(type_) then
			applyExtensionObject(type_, data.extensions)
			if data.type == "object" or data.type == "interface" then
				for _, ref in Object.entries(data.fields) do
					local fieldName = ref[1]
					local fieldData = ref[2]

					local field = type_:getFields():get(fieldName)

					if Boolean.toJSBoolean(field) then
						applyExtensionObject(field, fieldData.extensions)
						for _, ref in Object.entries(fieldData.arguments) do
							local arg, argData = table.unpack(ref, 1, 2)
							applyExtensionObject(
								Array.find(field.args, function(arg2)
									return arg2.name == arg
								end),
								argData
							)
						end
					end
				end
			elseif data.type == "input" then
				for _, ref in Object.entries(data.fields) do
					local fieldName, fieldData = table.unpack(ref, 1, 2)

					local field = type_:getFields():get(fieldName)

					applyExtensionObject(field, fieldData.extensions)
				end
			elseif data.type == "enum" then
				for _, ref in Object.entries(data.values) do
					local valueName, valueData = table.unpack(ref, 1, 2)
					local value = type_:getValue(valueName)

					applyExtensionObject(value, valueData)
				end
			end
		end
	end

	return schema
end

return exports