-- 9 of 10 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local parent2 = script.Parent.Parent.Parent
local parent3 = parent2.Parent

local LuauPolyfill = require(parent3.LuauPolyfill)

local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean

local uuid = require(parent2.utilities.common.makeUniqueId).uuid

local Slot2 = {}

local currentContext

local MISSING_VALUE = {}

local idCounter = 1

local function makeSlotClass()
	local Slot = {}
	Slot.__index = Slot

	function Slot.new()
		local self = setmetatable({}, Slot)

		self.id = Array.join({
			"slot",
			idCounter,
			DateTime.now().UnixTimestampMillis,

			uuid(),
		}, ":")
		idCounter += 1

		return self
	end

	function Slot:hasValue(): boolean
		local context = currentContext

		while context do
			if context.slots[self.id] then
				local value = context.slots[self.id]
				if value == MISSING_VALUE then
					break
				end
				if context ~= currentContext then
					currentContext.slots[self.id] = value
				end

				return true
			end

			context = context.parent
		end

		if currentContext then
			currentContext.slots[self.id] = MISSING_VALUE
		end

		return false
	end

	function Slot:getValue()
		if self:hasValue() then
			return currentContext.slots[self.id]
		end
		return nil
	end

	function Slot:withValue(value, callback, args, thisArg)
		local slots = { [self.id] = value }
		local parent = currentContext
		currentContext = {
			parent = parent,
			slots = slots,
		}
		local ok, result, hasReturned = pcall(function()
			return callback(thisArg, table.unpack(args or {})), true
		end)
		currentContext = parent

		if hasReturned then
			return result
		end
		if not ok then
			error(result)
		end
		return nil
	end

	function Slot.bind(callback)
		local context = currentContext
		return function(self, ...)
			local arguments = { ... }
			local saved = currentContext
			currentContext = context
			local ok, result = pcall(callback, self, table.unpack(arguments))
			currentContext = saved
			if not ok then
				error(result)
			end
			return result
		end
	end

	function Slot.noContext(callback, args, thisArg)
		if not currentContext then
			return callback(thisArg, table.unpack(args or {}))
		end

		local saved = currentContext
		local ok, result, hasReturned = pcall(function()
			currentContext = nil

			return callback(thisArg, table.unpack(args or {})), true
		end)

		currentContext = saved

		if hasReturned then
			return result
		end
		if not ok then
			error(result)
		end

		return nil
	end

	return Slot
end

local wrycontextSlot = Boolean.toJSBoolean(Array["@wry/context:Slot"]) and Array["@wry/context:Slot"]
if not wrycontextSlot then
	wrycontextSlot = makeSlotClass()
	pcall(function()
		Array["@wry/context:Slot"] = wrycontextSlot
	end)
end

Slot2.Slot = wrycontextSlot

return Slot2