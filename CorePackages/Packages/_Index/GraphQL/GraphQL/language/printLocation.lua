-- 7 of 8 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local LuauPolyfill = require(parent3.LuauPolyfill)
local Array = LuauPolyfill.Array

local String = LuauPolyfill.String

local getLocation = require(parent.location).getLocation

local whitespace
local leftPad
local printSourceLocation
local printPrefixedLines

local function printLocation(location)
	return printSourceLocation(location.source, getLocation(location.source, location.start))
end

function printSourceLocation(source, sourceLocation)
	local firstLineColumnOffset = source.locationOffset.column - 1
	local body = whitespace(firstLineColumnOffset) .. source.body

	local lineIndex = sourceLocation.line - 1 + 1
	local lineOffset = source.locationOffset.line - 1
	local lineNum = sourceLocation.line + lineOffset

	local columnOffset = sourceLocation.line == 1 and firstLineColumnOffset or 0
	local columnNum = sourceLocation.column + columnOffset
	local locationStr = source.name .. ":" .. lineNum .. ":" .. columnNum .. "\n"

	local lines = String.split(body, { "\r\n", "\n", "\r" })
	local locationLine = lines[lineIndex]

	if string.len(locationLine) > 120 then
		local subLineIndex = math.floor(columnNum / 80) + 1
		local subLineColumnNum = columnNum % 80
		local subLines = {}
		for i = 1, string.len(locationLine), 80 do
			table.insert(subLines, String.slice(locationLine, i, i + 80))
		end

		return locationStr .. printPrefixedLines(Array.concat(
			{ { tostring(lineNum), subLines[1] } },
			Array.map(Array.slice(subLines, 2, subLineIndex + 1), function(p)
				return { "", p }
			end),
			{ { " ", whitespace(subLineColumnNum - 1) .. "^" } },
			{ { "", subLines[subLineIndex + 1] } }
		))
	end

	return locationStr .. printPrefixedLines({
		{ lineNum - 1, lines[lineIndex - 1] },
		{ lineNum, locationLine },
		{ "", whitespace(columnNum - 1) .. "^" },
		{ lineNum + 1, lines[lineIndex + 1] },
	})
end

function printPrefixedLines(lines)
	local existingLines = Array.filter(lines, function(prev): boolean
		local line = prev[2]
		return line ~= nil
	end)

	local padLen = math.max(table.unpack(Array.map(existingLines, function(val): number
		local prefix = val[1]
		return string.len(prefix)
	end)))
	return Array.join(
		Array.map(existingLines, function(val)
			local prefix = val[1]
			local line = val[2]
			return leftPad(padLen, prefix) .. (line and line ~= "" and " | " .. line or " |")
		end),
		"\n"
	)
end

function whitespace(count: number): string
	return string.rep(" ", count)
end

function leftPad(len: number, str: string)
	return whitespace(len - string.len(str)) .. str
end

return {
	printSourceLocation = printSourceLocation,
	printLocation = printLocation,
}