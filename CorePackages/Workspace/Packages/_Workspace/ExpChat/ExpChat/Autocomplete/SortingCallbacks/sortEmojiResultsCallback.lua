local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local List = require(parent.llama).List
local EmojiList = require(parent.EmojiList)

return function(p)
	return List.sort(p, function(a: string, b: string): boolean
		if EmojiList[a].popularity == EmojiList[b].popularity then
			return a < b
		end
		return EmojiList[a].popularity < EmojiList[b].popularity
	end)
end