local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Autocomplete = script:FindFirstAncestor("Autocomplete")
local List = require(parent.llama).List

local TrieNode = require(Autocomplete.Trie.TrieNode)

local Trie = {}
Trie.__index = Trie

function Trie.new()
	local self = {}
	setmetatable(self, Trie)
	self.root = TrieNode.new("")
	return self
end

function Trie:insert(text: string)
	local root = self.root
	for i = 1, #text do
		local char = string.sub(text, i, i)
		if not root.children[char] then
			root.children[char] = TrieNode.new(char)
		end
		root = root.children[char]
	end
	root.isEndOfWord = true
end

function Trie:autocomplete(text: string)
	local v = {}
	local root = self.root
	for i = 1, #text do
		local char = string.sub(text, i, i)
		if root.children[char] then
			root = root.children[char]
		else
			return v
		end
	end
	v = self:helper(root, v, string.sub(text, 1, #text - 1))
	return v
end

function Trie:helper(root, p, text: string)
	if root.isEndOfWord then
		p = List.push(p, text .. root.data)
	end
	for _, child in pairs(root.children) do
		p = self:helper(child, p, text .. root.data)
	end
	return p
end

return Trie