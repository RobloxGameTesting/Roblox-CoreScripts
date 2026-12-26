-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local LuauPolyfill = require(parent3.LuauPolyfill)

local function didYouMean(firstArg, secondArg)
	local subMessage

	local suggestionsArg

	if secondArg then
		subMessage = firstArg
		suggestionsArg = secondArg
	else
		suggestionsArg = firstArg
	end

	local message = " Did you mean "
	if subMessage then
		message ..= subMessage .. " "
	end

	local suggestions = {}
	for i = 1, #suggestionsArg do
		suggestions[i] = ("%q"):format(suggestionsArg[i])
	end

	local suggestionsLength = #suggestions
	if suggestionsLength == 0 then
		return ""
	elseif suggestionsLength == 1 then
		return message .. suggestions[1] .. "?"
	elseif suggestionsLength == 2 then
		return message .. suggestions[1] .. " or " .. suggestions[2] .. "?"
	end

	local selected = {}
	table.move(suggestions, 1, 5, 1, selected)
	local lastItem = table.remove(selected)

	return message .. table.concat(selected, ", ") .. ", or " .. tostring(lastItem) .. "?"
end

return { didYouMean = didYouMean }