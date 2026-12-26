local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent

local Types = require(InlineRichText.Types)
local NodeType = require(InlineRichText.Enums.NodeType)
local result = require(InlineRichText.Logger):new(script.Name)
local Cryo = require(parent.Cryo)
local NodeConfig = require(InlineRichText.NodeConfig)

local NodeStack = {}
NodeStack.__index = NodeStack

function NodeStack.new()
	local self = setmetatable({}, NodeStack)
	self.__stack = {}
	self.__index = 1
	return self
end

function NodeStack:push(default)
	local result2 = NodeConfig.getByNode(default)
	if not result2 then
		return {}, false
	end

	local result3 = self:peek()
	local list = {}
	while result3 and not NodeConfig.isDescendant(result3, default) do
		if not self:__canCloseTop() then
			result:error("push: Cannot closeAndReduce top node. Last item in stack is not the root node")
			return list, false
		end
		local result4 = self:__closeTopAndReduce()
		if not result4 then
			result:error("push: Failed to closeAndReduce top node")
			return list, false
		end
		result3 = self:peek()
		table.insert(list, result4)
	end

	if not result3 and default.type == NodeType.Root then
		self:__push(default)
		return list, true
	end

	local v = result3 and NodeConfig.getByNode(result3)
	if v and v.children[default.type] then
		self:__push(default)
		return list, true
	end

	local result4 = NodeConfig.getByNode(default)
	local defaultParent = result4 and result4.defaultParent
	if not defaultParent then
		result:error(`push: No default parent found for node type {default.type}`)
		return list, false
	end
	local v2, v3 = self:pushDefault(defaultParent)
	list = Cryo.List.join(list, v2)
	if not v3 then
		return list, false
	end
	self:__push(default)
	return list, true
end

function NodeStack:pushDefault(p)
	local result2 = NodeConfig.getByType(p)
	if not result2 or not result2.getDefault then
		result:error(`pushDefault: No config or getDefault function found for node type {p}`)
		return {}, false
	end
	local default = result2.getDefault()
	return self:push(default)
end

function NodeStack:findAndClose(name: string)
	if not self:__has(name) then
		return {}, false
	end

	local result2 = {}
	local found = false
	while self:__canCloseTop() do
		local result3 = self:__closeTopAndReduce()
		if not result3 then
			result:error("findAndClose: Failed to closeAndReduce top node")
			return result2, false
		end
		table.insert(result2, result3)
		if result3.name == name then
			found = true
			break
		end
	end

	return result2, found
end

function NodeStack:buildRoot()
	while self:__canCloseTop() do
		local result2 = self:__closeTopAndReduce()
		if not result2 then
			result:error("buildRoot: Failed to closeAndReduce top node")
			break
		end
	end
	if #self.__stack == 0 then
		self:pushDefault(NodeType.Root)
	end

	local entry = self.__stack[1]
	if entry and entry.type ~= NodeType.Root then
		result:error("buildRoot: Last node on stack is not the root node")
	end

	return {
		name = "ROOT",
		text = "",
		type = NodeType.Root,
		children = entry.children,
		attributes = entry.attributes,
		index = entry.index,
	}
end

function NodeStack:peek()
	return self.__stack[#self.__stack]
end

function NodeStack:__push(default)
	local joined = Cryo.Dictionary.join(default, { index = self.__index })
	table.insert(self.__stack, joined)
	self.__index += 1
	return nil
end

function NodeStack:__closeTopAndReduce()
	local entry = self.__stack[#self.__stack]
	local entry2 = self.__stack[#self.__stack - 1]
	if not entry or not entry2 then
		result:error("closeTop: No top or next node found")
		return nil
	end

	local joined = Cryo.Dictionary.join(entry2, {
		children = Cryo.List.join(entry2.children, { entry }),
	})
	table.remove(self.__stack, #self.__stack)
	self.__stack[#self.__stack] = joined
	return {
		name = entry.name,
		text = "",
		type = entry.type,
		children = {},
		attributes = entry.attributes,
		index = entry.index,
	}
end

function NodeStack:__canCloseTop(): boolean
	return #self.__stack > 1
end

function NodeStack:__has(name: string): boolean
	return Cryo.List.findWhere(self.__stack, function(p)
		return p.name == name
	end) ~= nil
end

return NodeStack