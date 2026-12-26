local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)

local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object
local ParseGraphqlSdl = {}
local GraphQL = require(Package.GraphQL)

local Kind = GraphQL.Kind

local parse = GraphQL.parse
local Source = GraphQL.Source
local visit = GraphQL.visit
local isTypeSystemDefinitionNode = GraphQL.isTypeSystemDefinitionNode

local Print = GraphQL.print

local comments = require(script.Parent.comments)

local dedentBlockStringValue = comments.dedentBlockStringValue
local getLeadingCommentBlock = comments.getLeadingCommentBlock

local Interfaces = require(script.Parent.Interfaces)

local String = LuauPolyfill.String

local transformCommentsToDescriptions
local isDescribable

local function removeCommentsAndTrim(text: string) -- 1 equivalent call inferred from this helper
	local text2 = string.gsub(text, "(#[^*]*)", "")
	return String.trim(text2)
end

function ParseGraphqlSdl.parseGraphQLSDL(location: string?, text: string, p)
	local v = if p ~= nil then p else {}
	local document

	local success, result = pcall(function()
		if Boolean.toJSBoolean(v.commentDescriptions) and String.includes(text, "#") then
			document = transformCommentsToDescriptions(text, v)

			if Boolean.toJSBoolean(v.noLocation) then
				document = parse(Print(document), v)
			end
		else
			document = parse(Source.new(text, location), v)
		end
	end)
	if not success then
		if String.includes(result.message, "EOF") and removeCommentsAndTrim(text) == "" then -- inferred equivalent call
			document = { kind = Kind.DOCUMENT, definitions = {} }
		else
			error(result)
		end
	end

	return { location = location, document = document }
end

function transformCommentsToDescriptions(text: string, p)
	local v = if p ~= nil then p else {}
	local parsed = parse(text, Object.assign({}, v, { noLocation = false }))
	local result = visit(parsed, {
		leave = function(_, p)
			if Boolean.toJSBoolean(isDescribable(p)) then
				local leadingCommentBlock = getLeadingCommentBlock(p)
				if leadingCommentBlock ~= nil then
					local value = dedentBlockStringValue("\n" .. tostring(leadingCommentBlock))

					local block = String.includes(value, "\n")

					if not Boolean.toJSBoolean(p.description) then
						return Object.assign({}, p, {
							description = {
								kind = Kind.STRING,
								value = value,
								block = block,
							},
						})
					end
					return Object.assign({}, p, {
						description = Object.assign({}, p.description, {
							value = p.description.value .. "\n" .. value,
							block = true,
						}),
					})
				end
			end
		end,
	})

	return result
end
ParseGraphqlSdl.transformCommentsToDescriptions = transformCommentsToDescriptions

function isDescribable(p)
	return isTypeSystemDefinitionNode(p)
		or p.kind == Kind.FIELD_DEFINITION
		or p.kind == Kind.INPUT_VALUE_DEFINITION
		or p.kind == Kind.ENUM_VALUE_DEFINITION
end

ParseGraphqlSdl.isDescribable = isDescribable
return ParseGraphqlSdl