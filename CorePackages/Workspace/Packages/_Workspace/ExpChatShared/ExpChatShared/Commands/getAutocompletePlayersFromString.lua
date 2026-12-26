local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local Dictionary = require(parent.llama).Dictionary
local List = require(parent.llama).List

local function getAutocompletePlayersFromString(data, text: string)
	local list = {}
	text = string.lower(text)
	if string.sub(text, 1, 1) == "@" then
		local text2 = string.sub(text, 2)
		list = Dictionary.values(Dictionary.filter(data.byUsername, function(_, text)
			return string.find(text, "^" .. text2) ~= nil
		end))
	else
		local text2 = text
		local filtered = Dictionary.filter(data.byDisplayName, function(_, text)
			return string.find(text, "^" .. text2) ~= nil
		end)

		for _, list2 in pairs(filtered) do
			for _, item in ipairs(list2) do
				table.insert(list, item)
			end
		end
	end

	return List.map(list, function(item)
		return data.byUserId[tostring(item)]
	end)
end

return getAutocompletePlayersFromString