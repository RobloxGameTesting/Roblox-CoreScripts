local TrieNode = {}
TrieNode.__index = TrieNode

function TrieNode.new(data: string)
	local self = {}
	setmetatable(self, TrieNode)
	self.children = {}
	self.isEndOfWord = false
	self.data = data
	return self
end

return TrieNode