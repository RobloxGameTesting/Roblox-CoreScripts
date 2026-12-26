local ExpChat = script:FindFirstAncestor("ExpChat")
local Autocomplete = script:FindFirstAncestor("Autocomplete")
local FFlagExpChatAutocompleteSortedIndex = require(ExpChat.Flags.FFlagExpChatAutocompleteSortedIndex)
local SortedPrefixIndex = require(Autocomplete.SortedPrefixIndex)
local Trie = require(Autocomplete.Trie.Trie)

local AutocompleteText = {}
AutocompleteText.__index = AutocompleteText

function AutocompleteText.new(callback)
	local self = {}
	setmetatable(self, AutocompleteText)

	self.trie = if FFlagExpChatAutocompleteSortedIndex then SortedPrefixIndex.new() else Trie.new()
	self.trie = callback(self)
	if FFlagExpChatAutocompleteSortedIndex then
		self.trie:finalize()
	end

	return self
end

function AutocompleteText:getResults(p: string, callback)
	local autocomplete = self.trie:autocomplete(p)
	if callback then
		return callback(autocomplete)
	end

	return autocomplete
end

return AutocompleteText