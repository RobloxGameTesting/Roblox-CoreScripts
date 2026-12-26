local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)

return function(p)
	for _, globalEnabledCommand in ExpChatShared.GlobalCommands.getGlobalEnabledCommands() do
		p.trie:insert(globalEnabledCommand.alias[1])
	end
	return p.trie
end