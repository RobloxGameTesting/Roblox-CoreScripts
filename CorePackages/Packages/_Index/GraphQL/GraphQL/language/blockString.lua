-- 4 of 5 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local LuauPolyfill = require(parent3.LuauPolyfill)
local Array = LuauPolyfill.Array
local String = LuauPolyfill.String

local getBlockStringIndentation

local function dedentBlockStringValue(rawString: string)
	local lines = String.split(rawString, { "\r\n", "\n", "\r" })

	local commonIndent = getBlockStringIndentation(rawString)

	if commonIndent ~= 0 then
		for i = 2, #lines do
			lines[i] = String.slice(lines[i], commonIndent + 1)
		end
	end

	local startLine = 0
	while startLine < #lines and isBlank(lines[startLine + 1]) do
		startLine += 1
	end

	local endLine = #lines
	while startLine < endLine and isBlank(lines[endLine - 1 + 1]) do
		endLine -= 1
	end

	return Array.join(Array.slice(lines, startLine + 1, endLine + 1), "\n")
end

function isBlank(str: string): boolean
	for i = 1, #str do
		local charAtIndex = string.sub(str, i, i)
		if charAtIndex ~= " " and charAtIndex ~= "\t" then
			return false
		end
	end

	return true
end

function getBlockStringIndentation(value: string)
	local isFirstLine = true
	local isEmptyLine = true
	local indent = 0
	local commonIndent

	local count = 1
	local valueLen = string.len(value)
	while count <= valueLen do
		local charAtIndex = String.charCodeAt(value, count)
		if charAtIndex == 13 and String.charCodeAt(value, count + 1) == 10 then
			count += 1
		end

		if charAtIndex == 10 then
			isFirstLine = false
			isEmptyLine = true
			indent = 0
		elseif charAtIndex == 9 or charAtIndex == 32 then
			indent += 1
		else
			if isEmptyLine and isFirstLine ~= true and (commonIndent == nil or indent < commonIndent) then
				commonIndent = indent
			end

			isEmptyLine = false
		end

		count += 1
	end

	return commonIndent and commonIndent or 0
end

local function printBlockString(value: string, _indentation: string?, _preferMultipleLines: boolean?)
	local indentation = _indentation or ""
	local preferMultipleLines = _preferMultipleLines ~= nil and _preferMultipleLines
	local isSingleLine = string.find(value, "\n") == nil
	local hasLeadingSpace = string.sub(value, 1, 1) == " " or string.sub(value, 1, 1) == "\t"
	local hasTrailingQuote = string.sub(value, #value, #value) == '"'
	local hasTrailingSlash = string.sub(value, #value, #value) == "\\"
	local printAsMultipleLines = isSingleLine ~= true or hasTrailingQuote or hasTrailingSlash or preferMultipleLines

	local result = ""

	if printAsMultipleLines and (isSingleLine and hasLeadingSpace) ~= true then
		result ..= "\n" .. indentation
	end

	local result = result .. (indentation ~= "" and string.gsub(value, "\n", "\n" .. indentation) or value)
	if printAsMultipleLines then
		result ..= "\n"
	end
	return '"""' .. string.gsub(result, '"""', '\\"""') .. '"""'
end

return {
	getBlockStringIndentation = getBlockStringIndentation,
	dedentBlockStringValue = dedentBlockStringValue,
	printBlockString = printBlockString,
}