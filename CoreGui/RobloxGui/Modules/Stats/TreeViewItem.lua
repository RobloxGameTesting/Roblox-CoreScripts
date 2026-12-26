local TreeViewItem = {}
TreeViewItem.__index = TreeViewItem

function TreeViewItem.new(id, parent)
	local self = {}
	setmetatable(self, TreeViewItem)

	self._id = id
	self._parent = parent
	self._children = {}
	return self
end

function TreeViewItem:getValue()
	return self._value
end

function TreeViewItem:getLabel()
	return self._label
end

function TreeViewItem:getChildren()
	return self._children
end

function TreeViewItem:getId()
	return self._id
end

function TreeViewItem:getStackDepth()
	if self._parent == nil then
		return 0
	end
	return 1 + self._parent:getStackDepth()
end

function TreeViewItem:setLabelAndValue(label, value)
	self._label = label
	self._value = value
end

function TreeViewItem:getOrMakeChildById(id)
	for _, child in ipairs(self._children) do
		if child:getId() == id then
			return child
		end
	end

	local treeViewItem = TreeViewItem.new(id, self)
	table.insert(self._children, treeViewItem)
	return treeViewItem
end

function TreeViewItem:removeChildren()
	if not self._children then return end
	for _, child in ipairs(self._children) do
		child:removeChildren()
	end

	self._id = nil
	self._parent = nil
	self._children = nil
end

function TreeViewItem:removeChild(name)
	for _, child in ipairs(self._children) do
		if child:getId() == name then
			child:removeChildren()
			return
		end
	end
end

return TreeViewItem