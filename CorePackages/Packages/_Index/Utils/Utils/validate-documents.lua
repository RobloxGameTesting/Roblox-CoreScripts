local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array

local Error = LuauPolyfill.Error
local Map = LuauPolyfill.Map

local Promise = require(Package.Promise)

local ValidateDocuments = {}

local GraphQL = require(Package.GraphQL)
local Kind = GraphQL.Kind
local validate = GraphQL.validate

local specifiedRules = GraphQL.specifiedRules

local concatAST = GraphQL.concatAST

local versionInfo = GraphQL.versionInfo

local loaders = require(script.Parent.loaders)

local AggregateError = require(script.Parent.AggregateError).AggregateError

local createDefaultRules

function ValidateDocuments.validateGraphQlDocuments(p, items, p2)
	local v = if p2 ~= nil then p2 else createDefaultRules()
	return Promise.resolve():andThen(function()
		local map = Map.new()
		local list = {}

		for _, item in items do
			if item.document then
				local definitions = {}
				for _, definition in item.document.definitions do
					if definition.kind == Kind.FRAGMENT_DEFINITION then
						map:set(definition.name.value, definition)
					else
						table.insert(definitions, definition)
					end
				end
				table.insert(list, {
					location = item.location,
					document = { kind = Kind.DOCUMENT, definitions = definitions },
				})
			end
		end
		local list2 = {}
		local v2 = {
			kind = Kind.DOCUMENT,

			definitions = Array.concat({}, map:values()),
		}

		Promise.all(Array.map(list, function(item)
			return Promise.resolve():andThen(function()
				local concatAST2 = concatAST({ v2, item.document })
				local errors = validate(p, concatAST2, v)

				if #errors > 0 then
					table.insert(list2, { filePath = item.location, errors = errors })
				end
			end)
		end)):expect()
		return list2
	end)
end

function ValidateDocuments.checkValidationErrors(list)
	if #list > 0 then
		local errors = {}
		for _, item in list do
			for _, err in item.errors do
				local err2 = Error.new()
				err2.name = "GraphQLDocumentError"
				err2.message = ("%s: %s"):format(tostring(err2.name), tostring(err.message))
				err2.stack = err2.message

				if err.locations then
					for _, location in err.locations do
						err2.stack = tostring(err2.stack) .. ("\n    at %s:%s:%s"):format(
							tostring(item.filePath),
							tostring(location.line),
							tostring(location.column)
						)
					end
				end

				table.insert(errors, err2)
			end
		end
		error(AggregateError.new(
			errors,
			("GraphQL Document Validation failed with %s errors;\n  %s"):format(
				tostring(#errors),
				tostring(Array.join(
					Array.map(errors, function(err, index)
						return ("Error %s: %s"):format(tostring(index), tostring(err.stack))
					end),
					"\n\n"
				))
			)
		))
	end
end

function createDefaultRules()
	local v = { "NoUnusedFragmentsRule", "NoUnusedVariablesRule", "KnownDirectivesRule" }

	if versionInfo.major < 15 then
		v = Array.map(v, function(text): string
			local text2 = text:gsub("Rule$", "", 1)
			return text2
		end)
	end

	return Array.filter(specifiedRules, function(specifiedRule): boolean
		local info = debug.info(specifiedRule, "n")
		return not Array.includes(v, info)
	end)
end

ValidateDocuments.createDefaultRules = createDefaultRules
return ValidateDocuments