local CommonMark = script:FindFirstAncestor("CommonMark")
local SourceSpan = require(CommonMark.node.SourceSpan)

local Node = {}
Node.__index = Node

local v = table.freeze({})

function Node.new(kind: string, isBlock: boolean)
	return setmetatable({
		kind = kind,
		isBlock = isBlock,
		_parent = nil,
		_firstChild = nil,
		_lastChild = nil,
		_prev = nil,
		_next = nil,
		_sourceSpans = nil,
	}, Node)
end

function Node:accept(p)
	local fn = p["visit" .. self.kind]
	if fn == nil then
		fn = if self.isBlock then p.visitCustomBlock else p.visitCustomNode
	end
	fn(p, self)
end

function Node:getNext()
	return self._next
end

function Node:getPrevious()
	return self._prev
end

function Node:getFirstChild()
	return self._firstChild
end

function Node:getLastChild()
	return self._lastChild
end

function Node:getParent()
	return self._parent
end

function Node:setParent(parent)
	if self.isBlock and not parent.isBlock then
		error("Parent of block must also be block (can not be inline)")
	end
	self._parent = parent
end

function Node:appendChild(object)
	object:unlink()
	object:setParent(self)
	if self._lastChild ~= nil then
		self._lastChild._next = object
		object._prev = self._lastChild
	else
		self._firstChild = object
	end
	self._lastChild = object
end

function Node:prependChild(object)
	object:unlink()
	object:setParent(self)
	if self._firstChild ~= nil then
		self._firstChild._prev = object
		object._next = self._firstChild
		self._firstChild = object
	else
		self._firstChild = object
		self._lastChild = object
	end
end

function Node:unlink()
	if self._prev ~= nil then
		self._prev._next = self._next
	elseif self._parent ~= nil then
		self._parent._firstChild = self._next
	end
	if self._next ~= nil then
		self._next._prev = self._prev
	elseif self._parent ~= nil then
		self._parent._lastChild = self._prev
	end
	self._parent = nil
	self._next = nil
	self._prev = nil
end

function Node:insertAfter(object)
	object:unlink()
	object._next = self._next
	if object._next ~= nil then
		object._next._prev = object
	end
	object._prev = self
	self._next = object
	object._parent = self._parent
	if object._next == nil then
		object._parent._lastChild = object
	end
end

function Node:insertBefore(object)
	object:unlink()
	object._prev = self._prev
	if object._prev ~= nil then
		object._prev._next = object
	end
	object._next = self
	self._prev = object
	object._parent = self._parent
	if object._prev == nil then
		object._parent._firstChild = object
	end
end

function Node:getSourceSpans()
	return if self._sourceSpans ~= nil then self._sourceSpans else v
end

function Node:setSourceSpans(sourceSpans)
	if #sourceSpans == 0 then
		self._sourceSpans = nil
	else
		self._sourceSpans = table.clone(sourceSpans)
	end
end

function Node:addSourceSpan(sourceSpan)
	if self._sourceSpans == nil then
		self._sourceSpans = {}
	end
	table.insert(self._sourceSpans, sourceSpan)
end

function Node:toString(): string
	return `{self.kind}\{{self:toStringAttributes()}}`
end

Node.toStringAttributesByKind = {}

function Node:toStringAttributes()
	local toStringAttribute = Node.toStringAttributesByKind[self.kind]
	return if toStringAttribute ~= nil then toStringAttribute(self) else ""
end

return Node