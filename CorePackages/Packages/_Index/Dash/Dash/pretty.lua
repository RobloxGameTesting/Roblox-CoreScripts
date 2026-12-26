-- 6 of 7 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there; others: prettyLines

local Dash = script.Parent
local Types = require(Dash.Types)

local append = require(Dash.append)
local assign = require(Dash.assign)
local cycles = require(Dash.cycles)
local includes = require(Dash.includes)
local join = require(Dash.join)
local map = require(Dash.map)
local keys = require(Dash.keys)
local slice = require(Dash.slice)

local concat = table.concat
local insert = table.insert
local sort = table.sort

local function indentLines(p, indent: string) -- 2 equivalent calls inferred from this helper
	return map(p, function(p: string)
		return indent .. p
	end)
end

local function sortObjectKeys(object) -- 1 equivalent call inferred from this helper
	local objectKeys = keys(object)
	sort(objectKeys, function(a, b): boolean
		if type(a) == "number" and type(b) == "number" then
			return a < b
		end
		return tostring(a) < tostring(b)
	end)

	return objectKeys
end

local function constructValueOptions(options, object)
	return (assign(
		{
			visited = {},
			indent = "\t",
			depth = 2,
		},
		options,
		{
			depth = options.depth and options.depth - 1 or nil,
			cycles = options.cycles or cycles(object, options.depth, {
				visited = {},
				refs = {},
				nextRef = 0,
				depth = options.depth,
				omit = options.omit or {},
			}),
		}
	))
end

local function insertClosedBracket(lines, multiline: boolean, first: boolean) -- 1 equivalent call inferred from this helper
	if multiline then
		if first then
			lines[#lines] = lines[#lines] .. "}"
		else
			insert(lines, "}")
		end
	else
		lines[#lines] = ("%s}"):format(lines[#lines])
	end
end

local pretty

local function prettyLines(value, options)
	local options2 = options or {}
	if type(value) == "table" then
		local options3 = constructValueOptions(options2, value)

		if options3.depth == -1 then
			return { "..." }
		end
		if options3.visited[value] then
			return { "&" .. options3.cycles.refs[value] }
		end

		options3.visited[value] = true

		local multiline = options3.multiline
		local text = multiline and "," or ", "
		local ref = options3.cycles.refs[value]
		local text2 = ref and ("<%s>"):format(ref) or ""
		local texts = { text2 .. "{" }

		local options4 = join(options3, {
			noQuotes = true,
			multiline = false,
		})

		local minSortedObjectKey = 0
		local first = true
		local sortedObjectKeys = sortObjectKeys(value) -- inferred equivalent call
		if #value > 0 and options3.arrayLength then
			texts[1] = ("#%d %s"):format(#value, texts[1])
		end

		for _, sortedObjectKey in ipairs(sortedObjectKeys) do
			if type(sortedObjectKey) == "number" and sortedObjectKey == minSortedObjectKey + 1 then
				minSortedObjectKey = sortedObjectKey
			end

			if options3.omit and includes(options3.omit, sortedObjectKey) then
				continue
			end

			local entry = value[sortedObjectKey]
			local flag = type(sortedObjectKey) == "number"
				and sortedObjectKey >= 1
				and sortedObjectKey <= minSortedObjectKey

			if first then
				first = false
			else
				texts[#texts] = texts[#texts] .. text
			end

			if multiline then
				if flag then
					append(texts, indentLines(prettyLines(entry, options3), options3.indent))
				else
					local prettyLines2 = prettyLines(sortedObjectKey, options4)
					local indentLines2 = indentLines(prettyLines2, options3.indent) -- inferred equivalent call
					local prettyLines3 = prettyLines(entry, options3)
					local slice2 = slice(prettyLines3, 2)
					local indentLines3 = indentLines(slice2, options3.indent) -- inferred equivalent call

					indentLines2[#indentLines2] = ("%s = %s"):format(indentLines2[#indentLines2], prettyLines3[1])
					append(texts, indentLines2)
					append(texts, indentLines3)
				end
			elseif flag then
				texts[#texts] = texts[#texts] .. pretty(entry, options3)
			else
				texts[#texts] = texts[#texts] .. pretty(sortedObjectKey, options4) .. " = " .. pretty(entry, options3)
			end
		end

		insertClosedBracket(texts, multiline, first) -- inferred equivalent call

		return texts
	elseif type(value) == "string" and options2 and not options2.noQuotes then
		return { ('"%s"'):format(value) }
	end
	return { tostring(value) }
end

pretty = function(object, options): string
	return concat(prettyLines(object, options), "\n")
end

return pretty