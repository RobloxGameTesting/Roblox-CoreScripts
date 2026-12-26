local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local List = require(parent.llama).List
local Dictionary = require(parent.llama).Dictionary
local EmojiList = require(parent.EmojiList)

local keys = Dictionary.keys(EmojiList)

return function(p)
	if p.trie.setKeys then
		p.trie:setKeys(keys)
	else
		List.map(keys, function(key)
			p.trie:insert(key)
		end)
	end

	return p.trie
end