-- 4 of 4 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local Packages = srcWorkspace.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local setTimeout = LuauPolyfill.setTimeout
local clearTimeout = LuauPolyfill.clearTimeout

local InteractionManager = {
	runAfterInteractions = function(self, callback)
		callback()
		return nil
	end,
}

local Batchinator = {}
Batchinator.__index = Batchinator

function Batchinator.new(callback, delayMS: number)
	local self = setmetatable({}, Batchinator)
	self._delay = delayMS
	self._callback = callback
	return self
end

function Batchinator:dispose(options_)
	local options = options_ or { abort = false }

	if self._taskHandle then
		self._taskHandle.cancel()
		if not options.abort then
			self._callback()
		end
		self._taskHandle = nil
	end
end

function Batchinator:schedule()
	if self._taskHandle then
		return
	end

	local timeoutHandle = setTimeout(function()
		self._taskHandle = InteractionManager:runAfterInteractions(function()
			self._taskHandle = nil
			self._callback()
		end)
	end, self._delay)

	self._taskHandle = {
		cancel = function()
			return clearTimeout(timeoutHandle)
		end,
	}
end

return Batchinator