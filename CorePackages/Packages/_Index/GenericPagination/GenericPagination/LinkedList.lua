-- 4 of 4 functions are the same as in GenericPagination 0.1.1 (Roblox, MIT) and take their names from there

local LinkedList = {}
LinkedList.__index = LinkedList

function LinkedList.createNode(value)
	local node = {
		previous = nil,
		next = nil,
		value = value,
	}

	setmetatable(node, LinkedList)

	return node
end

function LinkedList:CreateNext(value)
	local nextNode = {
		previous = self,
		next = self.next,
		value = value or {},
	}

	if self.next then
		self.next.previous = nextNode
	end

	setmetatable(nextNode, LinkedList)
	self.next = nextNode
	return nextNode
end

function LinkedList:CreatePrevious(value)
	local previousNode = {
		previous = self.previous,
		next = self,
		value = value or {},
	}

	if self.previous then
		self.previous.next = previousNode
	end

	setmetatable(previousNode, LinkedList)
	self.previous = previousNode
	return previousNode
end

return LinkedList