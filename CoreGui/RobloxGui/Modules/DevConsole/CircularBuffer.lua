local GetFFlagVoiceDebugConsoleV2 = require(script.Parent.Components.VoiceDebug.GetFFlagVoiceDebugConsoleV2)

local CircularBuffer = {}
CircularBuffer.__index = CircularBuffer

function CircularBuffer.new(maxSize)
	assert(maxSize, "Cannot initialize CircularBuffer with nil")
	assert(maxSize > 0, "Cannot initialize CircularBuffer to size < 1")

	local self = {}
	setmetatable(self, CircularBuffer)

	self._data = {}
	self._backIndex = 0
	self._maxSize = maxSize

	return self
end

function CircularBuffer:reset()
	self._data = {}
	self._backIndex = 0
end

function CircularBuffer:getSize()
	return #self._data
end

function CircularBuffer:getMaxSize()
	return self._maxSize
end

function CircularBuffer:setSize(maxSize)
	assert(maxSize, "Cannot set CircularBuffer with nil")
	assert(maxSize > 0, "Cannot set CircularBuffer to size < 1")
	if maxSize == self._maxSize then
		return
	end

	local iterator = self:iterator()
	local entry = iterator:next()
	local nexts = {}
	local backIndex = 0
	while entry and backIndex < maxSize do
		local v = backIndex + 1

		nexts[v] = { entry = entry }

		if nexts[backIndex] then
			nexts[backIndex]._next = nexts[v]
		end

		backIndex = v
		entry = iterator:next()
	end

	self._data = nexts
	self._backIndex = backIndex
	self._maxSize = maxSize
end

function CircularBuffer:getFrontIndex()
	local v = self._backIndex + 1
	if not self._data[v] then
		return 1
	end
	return v
end

function CircularBuffer:front()
	local frontIndex = self:getFrontIndex()
	if self._data[frontIndex] then
		return self._data[frontIndex].entry
	end
	return nil
end

function CircularBuffer:back()
	if self._data[self._backIndex] then
		return self._data[self._backIndex].entry
	end
	return nil
end

function CircularBuffer:iterator()
	return {
		data = self._data[self:getFrontIndex()],

		next = function(self)
			local data = self.data
			if data then
				self.data = self.data._next
			end
			return data and data.entry
		end,
	}
end

function CircularBuffer:getData()
	return self._data
end

if GetFFlagVoiceDebugConsoleV2() then
	function CircularBuffer:clone()
		local circularBuffer = CircularBuffer.new(self._maxSize)
		local nexts = {}
		for k, v in self._data do
			nexts[k] = { entry = v.entry }
		end
		for i, v in self._data do
			if v._next then
				local index = i % self._maxSize + 1
				nexts[i]._next = nexts[index]
			end
		end
		circularBuffer._data = nexts
		circularBuffer._backIndex = self._backIndex
		return circularBuffer
	end
end

function CircularBuffer:at(p)
	assert(p, "Cannot index CircularBuffer with nil")

	local frontIndex = self:getFrontIndex()
	frontIndex = (frontIndex + p - 2) % self._maxSize + 1
	if self._data[frontIndex] then
		return self._data[frontIndex].entry
	end
	return nil
end

function CircularBuffer:reverseAt(p)
	local backIndex = self._backIndex
	backIndex = (backIndex - p) % self._maxSize + 1
	if self._data[backIndex] then
		return self._data[backIndex].entry
	end
	return nil
end

function CircularBuffer:push_back(entry)
	local backIndex = self._backIndex
	local backIndex2 = self._backIndex + 1
	if backIndex2 > self._maxSize then
		backIndex2 = 1
	end

	local prev = self._data[backIndex2]
	self._data[backIndex2] = { entry = entry }

	if backIndex > 0 then
		self._data[backIndex]._next = self._data[backIndex2]
		if prev then
			prev._next = nil
		end
	end

	self._backIndex = backIndex2
	return prev and prev.entry
end

return CircularBuffer