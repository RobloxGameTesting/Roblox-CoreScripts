local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local Types = require(ViewRecycler.Core.Types)
local createEvent = require(ViewRecycler.Internal.createEvent)

local function createMutationController(callback, callback2, callback3, callback4)
	local event = createEvent()
	local count = 0
	local list = {}
	local v

	local function flush()
		local previousItemCount = v
		local changes = list
		list = {}
		v = nil
		event.fire({
			changes = changes,
			previousItemCount = previousItemCount,
			itemCount = callback(),
		})
	end

	local function queueChanges(items, p: number) -- 2 equivalent calls inferred from this helper
		if #list == 0 then
			v = p
		end
		for _, item in items do
			table.insert(list, item)
		end
	end

	local function emitMany(items, p: number)
		queueChanges(items, p) -- inferred equivalent call
		if count == 0 then
			flush()
		end
	end

	local function emit(p, p2: number)
		queueChanges({ p }, p2) -- inferred equivalent call
		if count == 0 then
			flush()
		end
	end

	local function transaction(callback)
		local result = callback2()
		local clone = table.clone(list)
		local v2 = v
		count += 1
		local results = table.pack(pcall(function(): boolean
			callback()
			return true
		end))
		count -= 1
		if not results[1] then
			callback3(result)
			list = clone
			v = v2
			error(results[2], 0)
		end
		if callback4 ~= nil then
			callback4(result)
		end
		if count == 0 and #list > 0 then
			flush()
		end
	end

	return {
		subscribe = event.connect,
		emit = emit,
		emitMany = emitMany,
		transaction = transaction,
	}
end

return createMutationController