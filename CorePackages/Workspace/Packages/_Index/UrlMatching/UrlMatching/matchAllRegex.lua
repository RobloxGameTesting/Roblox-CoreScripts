local parent = script.Parent
local parent2 = parent.Parent

local RegExp = require(parent2.RegExp)

local function matchAllRegex(input: string, object)
	local matchedTexts = object:exec(input)
	if not matchedTexts then
		return {}
	end

	local index = matchedTexts.index
	local matchedText = matchedTexts[1]
	local capturedGroups = {}
	if #matchedTexts > 1 then
		for i = 2, #matchedTexts do
			table.insert(capturedGroups, matchedTexts[i])
		end
	end

	local index2 = utf8.offset(input, index)
	local input2 = input:sub(index2 + #matchedText)
	local list = matchAllRegex(input2, object)

	return {
		{
			index = index2,
			input = input,
			matchedText = matchedText,
			capturedGroups = capturedGroups,
		},
		unpack(list),
	}
end

return matchAllRegex