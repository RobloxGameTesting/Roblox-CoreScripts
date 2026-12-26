local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)

local Boolean = LuauPolyfill.Boolean
local Error = LuauPolyfill.Error
local ParseGraphqlJson = {}
local GraphQL = require(Package.GraphQL)
local buildClientSchema = GraphQL.buildClientSchema

local loaders = require(script.Parent.loaders)

local types = require(script.Parent.types)

local String = LuauPolyfill.String
local json = require(script.Parent.json)

local function stripBOM(p: string) -- 1 equivalent call inferred from this helper
	p = tostring(p)

	if String.charCodeAt(p, 1) == 65279 then
		p = String.slice(p, 2)
	end

	return p
end
local function parseBOM(p: string) -- 1 equivalent call inferred from this helper
	return json.parse(stripBOM(p)) -- inferred equivalent call
end
function ParseGraphqlJson.parseGraphQLJSON(location: string, p: string, p2)
	local bom = parseBOM(p) -- inferred equivalent call
	if Boolean.toJSBoolean(bom.data) then
		bom = bom.data
	end
	if bom.kind == "Document" then
		return { location = location, document = bom }
	elseif Boolean.toJSBoolean(bom.__schema) then
		return { location = location, schema = buildClientSchema(bom, p2) }
	elseif typeof(bom) == "string" then
		return { location = location, rawSDL = bom }
	end
	error(Error.new("Not valid JSON content"))
end

return ParseGraphqlJson