-- 6 of 7 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local LuauPolyfill = require(parent3.LuauPolyfill)
local Array = LuauPolyfill.Array
local Error = LuauPolyfill.Error

local devAssert = require(parent2.jsutils.devAssert).devAssert
local ErrorGraphQLError = require(parent2.error.GraphQLError)
local GraphQLError = ErrorGraphQLError.GraphQLError

local ast = require(parent2.language.ast)

local schema2 = require(parent2.type.schema)

local languageVisitor = require(parent2.language.visitor)
local visit = languageVisitor.visit
local visitInParallel = languageVisitor.visitInParallel
local assertValidSchema = require(parent2.type.validate).assertValidSchema
local UtilitiesTypeInfo = require(parent2.utilities.TypeInfo)
local TypeInfo = UtilitiesTypeInfo.TypeInfo

local visitWithTypeInfo = UtilitiesTypeInfo.visitWithTypeInfo
local specifiedRules2 = require(parent.specifiedRules)
local specifiedRules = specifiedRules2.specifiedRules
local specifiedSDLRules = specifiedRules2.specifiedSDLRules
local ValidationContext2 = require(parent.ValidationContext)
local SDLValidationContext = ValidationContext2.SDLValidationContext
local ValidationContext = ValidationContext2.ValidationContext

local exports = {}

function exports.validate(schema, documentAST, _rules, _options, _typeInfo)
	local rules = _rules or specifiedRules
	local options = _options or { maxErrors = nil }
	local typeInfo = _typeInfo or TypeInfo.new(schema)

	devAssert(documentAST, "Must provide document.")

	assertValidSchema(schema)

	local abortObj = {}
	local errors = {}
	local context = ValidationContext.new(schema, documentAST, typeInfo, function(error_)
		if options.maxErrors ~= nil and #errors >= options.maxErrors then
			table.insert(
				errors,
				GraphQLError.new(
					"Too many validation errors, error limit reached. Validation aborted."
				)
			)

			error(abortObj)
		end

		table.insert(errors, error_)
	end)

	local visitor = visitInParallel(Array.map(rules, function(rule)
		return rule(context)
	end))

	local ok, result = pcall(function()
		visit(documentAST, visitWithTypeInfo(typeInfo, visitor))
	end)

	if not ok and result ~= abortObj then
		error(result)
	end

	return errors
end

function exports.validateSDL(documentAST, schemaToExtend, _rules)
	local rules = _rules or specifiedSDLRules
	local errors = {}
	local context = SDLValidationContext.new(documentAST, schemaToExtend, function(err)
		table.insert(errors, err)
	end)
	local visitors = Array.map(rules, function(rule)
		return rule(context)
	end)
	visit(documentAST, visitInParallel(visitors))
	return errors
end

function exports.assertValidSDL(documentAST)
	local errors = exports.validateSDL(documentAST)
	if #errors ~= 0 then
		error(Error.new(table.concat(
			Array.map(errors, function(err)
				return err.message
			end),
			"\n\n"
		)))
	end
end

function exports.assertValidSDLExtension(documentAST, schema)
	local errors = exports.validateSDL(documentAST, schema)
	if #errors ~= 0 then
		error(Error.new(table.concat(
			Array.map(errors, function(error_)
				if typeof(error_) == "string" then
					return error_
				end
				return error_.message
			end),
			"\n\n"
		)))
	end
end

return exports