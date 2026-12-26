local TextChatService = game:GetService("TextChatService")
local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local List = require(parent.llama).List
local ExpChatShared = require(parent.ExpChatShared)
local initialCommands = require(script.Parent.initialCommands)

local descendants = {}

local function getCommandKeys()
	local primaryAlias = {}
	local descendants2 = TextChatService:GetDescendants()
	for _, descendant in ipairs(descendants2) do
		if descendant.ClassName == "TextChatCommand" and string.sub(descendant.PrimaryAlias, 1, 1) == "/" then
			if descendant.AutocompleteVisible then
				table.insert(primaryAlias, descendant.PrimaryAlias)
			end
			table.insert(descendants, descendant)
		end
	end
	return primaryAlias
end

return function(p)
	local commandKeys = getCommandKeys()
	List.map(commandKeys, function(commandKey)
		p.trie:insert(commandKey)
	end)

	for _, virtualLocalEnabledCommand in ExpChatShared.Commands.getVirtualLocalEnabledCommands() do
		for _, alia in virtualLocalEnabledCommand.alias do
			p.trie:insert(alia)
		end
	end

	initialCommands(descendants)
	return p.trie
end