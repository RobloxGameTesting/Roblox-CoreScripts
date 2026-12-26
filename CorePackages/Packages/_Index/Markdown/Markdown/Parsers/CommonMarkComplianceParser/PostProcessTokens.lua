local Markdown = script:FindFirstAncestor("Markdown")
local Types = require(Markdown.Types)

local EmphasisParser = require(script.Parent.EmphasisParser)
local Flags = require(Markdown.Parent.MarkdownCore).Flags

local functions = {}

function functions.postProcessTokens(list)
	local result = {}
	local v = 1
	local flag = false

	for i = 1, #list do
		local item = list[i]

		local v2 = flag and item.name == "TABLE_DIVIDER"
		if Flags.FFlagMarkdownTables and item.isBlock then
			flag = item.name == "TABLE_ROW"
		end

		if item.isBlock or item.name == "LINE_BREAK" or v2 then
			if i > v then
				local result2 = EmphasisParser.processEmphasisRun(list, v, i - 1)
				for _, v3 in result2 do
					table.insert(result, v3)
				end
			end

			table.insert(result, item)
			v = i + 1
		end
	end

	if v <= #list then
		local result2 = EmphasisParser.processEmphasisRun(list, v, #list)
		for _, v2 in result2 do
			table.insert(result, v2)
		end
	end

	return result
end

return functions.postProcessTokens