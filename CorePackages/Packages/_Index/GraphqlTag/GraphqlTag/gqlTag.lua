local Package = script.Parent.Parent

local GraphQL = require(Package.GraphQL)
local parse = GraphQL.parse

local LuauPolyfill = require(Package.LuauPolyfill)
local Map = LuauPolyfill.Map
local Set = LuauPolyfill.Set
local String = LuauPolyfill.String
local Object = LuauPolyfill.Object
local Array = LuauPolyfill.Array
local console = LuauPolyfill.console

local map = Map.new(nil)
local map2 = Map.new(nil)
local flag = true
local experimentalFragmentVariables = false
local function normalize(text: string) -- 2 equivalent calls inferred from this helper
	local text2 = text:gsub(",+%s+", " ")
	return String.trim(text2)
end

local function cacheKeyFromLoc(data)
	return normalize(data.source.body:sub(data.start, data._end))
end

local function processFragments(p)
	local set = Set.new(nil)
	local definitions = {}

	for i = 1, #p.definitions do
		local definition = p.definitions[i]
		if definition.kind == "FragmentDefinition" then
			local value = definition.name.value
			local loc = definition.loc
			local result = normalize(loc.source.body:sub(loc.start, loc._end)) -- inferred equivalent call

			local v = map2:get(value)
			if v and not v:has(result) then
				if flag then
					console.warn(
						"Warning: fragment with name " .. value .. " already exists.\n"
							.. "graphql-tag enforces all fragment names across your application to be unique; read more about\n"
							.. "this in the docs: http://dev.apollodata.com/core/fragments.html#unique-names"
					)
				end
			elseif not v then
				v = Set.new()

				map2:set(value, v)
			end
			v:add(result)
			if not set:has(result) then
				set:add(result)
				table.insert(definitions, definition)
			end
		else
			table.insert(definitions, definition)
		end
	end
	return Object.assign({}, p, { definitions = definitions })
end

local function stripLoc(p)
	local set = Set.new(nil)
	for i = 1, #set do
		local entry = set[i]
		if entry.loc then
			set:delete(entry.loc)
		end
		for j = 1, #Object.keys(entry) do
			local entry2 = Object.keys(entry)[j]
			local entry3 = entry[tostring(entry2)]
			if entry3 and typeof(entry3) == "table" and not Array.isArray(entry3) then
				set:add(entry3)
			end
		end
	end

	local loc = p.loc
	if loc then
		loc.startToken = nil
		loc.endToken = nil
	end
	return p
end

local function parseDocument(value: string)
	local result = normalize(value) -- inferred equivalent call
	if not map:has(result) then
		local parsed = parse(value, {
			experimentalFragmentVariables = experimentalFragmentVariables,
		})

		if not parsed or parsed.kind ~= "Document" then
			error("Not a valid GraphQL document.")
		end

		map:set(
			result,
			stripLoc(processFragments(parsed))
		)
	end
	return (map:get(result))
end

local function gql(value)
	if typeof(value) == "string" then
		return parseDocument(value)
	elseif typeof(value) == "table" and value.kind == "Document" then
		return value
	end
	error(
		"graphql-tag-lua does not currently support non-strings or Fragments. Please file an issue or PR if you need this feature added."
	)
end

function resetCaches()
	map:clear()
	map2:clear()
end

function disableFragmentWarnings()
	flag = false
end

function enableExperimentalFragmentVariables()
	experimentalFragmentVariables = true
end

function disableExperimentalFragmentVariables()
	experimentalFragmentVariables = false
end

local v = {
	gql = gql,
	resetCaches = resetCaches,
	disableFragmentWarnings = disableFragmentWarnings,
	enableExperimentalFragmentVariables = enableExperimentalFragmentVariables,
	disableExperimentalFragmentVariables = disableExperimentalFragmentVariables,
}
return {
	default = gql,
	gql = gql,
	resetCaches = v.resetCaches,
	disableFragmentWarnings = v.disableFragmentWarnings,
	enableExperimentalFragmentVariables = v.enableExperimentalFragmentVariables,
	disableExperimentalFragmentVariables = v.disableExperimentalFragmentVariables,
}