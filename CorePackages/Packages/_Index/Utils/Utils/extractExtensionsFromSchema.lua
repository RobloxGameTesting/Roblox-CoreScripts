local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local ExtractExtensionsFromSchema = {}

local mapSchema = require(script.Parent.mapSchema).mapSchema

local GraphQL = require(Package.GraphQL)

local types = require(script.Parent.types)

local MapperKind = require(script.Parent.Interfaces).MapperKind

function ExtractExtensionsFromSchema.extractExtensionsFromSchema(p)
	local extensionsFromSchema = {
		schemaExtensions = Boolean.toJSBoolean(p.extensions) and p.extensions or {},
		types = {},
	}
	mapSchema(p, {
		[tostring(MapperKind.OBJECT_TYPE)] = function(p)
			extensionsFromSchema.types[tostring(p.name)] = {
				fields = {},
				type = "object",
				extensions = Boolean.toJSBoolean(p.extensions) and p.extensions or {},
			}

			return p
		end,
		[tostring(MapperKind.INTERFACE_TYPE)] = function(p)
			extensionsFromSchema.types[tostring(p.name)] = {
				fields = {},
				type = "interface",

				extensions = if Boolean.toJSBoolean(p.extensions) then p.extensions else {},
			}

			return p
		end,
		[tostring(MapperKind.FIELD)] = function(p, key, key2)
			extensionsFromSchema.types[key2].fields[key] = {
				arguments = {},

				extensions = if Boolean.toJSBoolean(p.extensions) then p.extensions else {},
			}

			local args = p.args
			if args ~= nil then
				for _, list in args do
					local v = table.unpack(list)

					local arguments = extensionsFromSchema.types[key2].fields[key].arguments
					arguments[tostring(v)] = Boolean.toJSBoolean(args[tostring(v)].extensions) and args[tostring(v)].extensions or {}
				end
			end

			return p
		end,

		[tostring(MapperKind.ENUM_TYPE)] = function(p)
			extensionsFromSchema.types[tostring(p.name)] = {
				values = {},
				type = "enum",
				extensions = Boolean.toJSBoolean(p.extensions) and p.extensions or {},
			}

			return p
		end,
		[tostring(MapperKind.ENUM_VALUE)] = function(p, key, _, key2)
			extensionsFromSchema.types[key].values[key2] = Boolean.toJSBoolean(p.extensions) and p.extensions or {}
			return p
		end,

		[tostring(MapperKind.SCALAR_TYPE)] = function(p)
			extensionsFromSchema.types[tostring(p.name)] = {
				type = "scalar",
				extensions = Boolean.toJSBoolean(p.extensions) and p.extensions or {},
			}

			return p
		end,
		[tostring(MapperKind.UNION_TYPE)] = function(p)
			extensionsFromSchema.types[tostring(p.name)] = {
				type = "union",
				extensions = Boolean.toJSBoolean(p.extensions) and p.extensions or {},
			}

			return p
		end,
		[tostring(MapperKind.INPUT_OBJECT_TYPE)] = function(p)
			extensionsFromSchema.types[tostring(p.name)] = {
				fields = {},
				type = "input",
				extensions = Boolean.toJSBoolean(p.extensions) and p.extensions or {},
			}

			return p
		end,
		[tostring(MapperKind.INPUT_OBJECT_FIELD)] = function(p, key, key2)
			extensionsFromSchema.types[key2].fields[key] = {
				extensions = Boolean.toJSBoolean(p.extensions) and p.extensions or {},
			}
			return p
		end,
	})

	return extensionsFromSchema
end

return ExtractExtensionsFromSchema