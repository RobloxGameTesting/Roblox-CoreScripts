local class = {}
class.__index = class

function class.new(data: string)
	local self = setmetatable({}, class)
	self.children = {}
	self.isEndOfWord = false
	self.data = data
	return self
end

local Trie = {}
Trie.__index = Trie

function Trie.new()
	local self = setmetatable({}, Trie)
	self.root = class.new("")
	return self
end

function Trie:insert(text: string)
	local root = self.root
	for i = 1, #text do
		local char = string.sub(text, i, i)
		if not root.children[char] then
			root.children[char] = class.new(char)
		end
		root = root.children[char]
	end
	root.isEndOfWord = true
end

function Trie:autocomplete(text: string)
	local list = {}
	local root = self.root
	for i = 1, #text do
		local char = string.sub(text, i, i)
		if root.children[char] then
			root = root.children[char]
		else
			return list
		end
	end
	self:_collect(root, list, string.sub(text, 1, #text - 1))
	return list
end

function Trie:_collect(root, list, text: string)
	if root.isEndOfWord then
		table.insert(list, text .. root.data)
	end
	for _, child in pairs(root.children) do
		self:_collect(child, list, text .. root.data)
	end
end

return Trie