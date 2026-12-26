-- 4 of 5 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local LuauPolyfill = require(parent3.LuauPolyfill)
local Array = LuauPolyfill.Array
local String = LuauPolyfill.String

function dedent(strings, ...)
	local values = { ... }

	local str = ""

	if Array.isArray(strings) then
		for i = 1, #strings do
			str ..= strings[i]
			if i <= #values then
				local value = values[i]

				str ..= value
			end
		end
	else
		str = strings
	end

	local trimmedStr = removeTrailingSpacesAndTabs(removeLeadingNewLines(str))
	local indent = ""
	for i = 1, string.len(trimmedStr) do
		local char = string.sub(trimmedStr, i, i)
		if char ~= " " and char ~= "\t" then
			break
		end
		indent ..= char
	end

	return removeCommonIndent(trimmedStr, indent)
end

function removeLeadingNewLines(str: string)
	local leadingNewLinesMatch = String.findOr(str, { "\n*" })

	if leadingNewLinesMatch ~= nil and leadingNewLinesMatch.index == 1 then
		str = string.sub(str, string.len(leadingNewLinesMatch.match) + 1)
	end
	return str
end

function removeTrailingSpacesAndTabs(str: string): string
	local lastMatch
	local init = 1
	repeat
		local match = String.findOr(str, { " +", "\t+" }, init)

		if match ~= nil then
			if lastMatch ~= nil and lastMatch.index + string.len(lastMatch.match) == match.index then
				lastMatch = {
					index = lastMatch.index,
					match = lastMatch.match .. match.match,
				}
			else
				lastMatch = match
			end

			init = match.index + string.len(match.match)
		end
	until match == nil or init > string.len(str)
	if lastMatch ~= nil and lastMatch.index + string.len(lastMatch.match) == string.len(str) + 1 then
		return string.sub(str, 1, lastMatch.index - 1)
	end
	return str
end

function removeCommonIndent(str: string, commonIndent: string)
	local trimmedStr = string.gsub(str, commonIndent, "", 1)
	trimmedStr = string.gsub(trimmedStr, "\n" .. commonIndent, "\n")
	return trimmedStr
end

return { dedent = dedent }