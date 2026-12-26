local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local Types = require(ViewRecycler.Core.Types)
local createEvent = require(ViewRecycler.Internal.createEvent)
local readDenseRange = require(script.Parent.readDenseRange)

local function createTranslatedDataSource(getItemCount, getItem, getItemKey, callback)
	local event = createEvent()
	local count = 0
	local fn

	local function subscribe(callback2)
		if count == 0 then
			fn = callback(event.fire)
		end
		count += 1
		local fn2 = event.connect(callback2)
		local flag = true
		return function()
			if not flag then
				return
			end
			flag = false
			fn2()
			count -= 1
			if count == 0 and fn ~= nil then
				fn()
				fn = nil
			end
		end
	end

	return {
		getItemCount = getItemCount,
		getItem = getItem,
		getItemKey = getItemKey,
		getItems = function(a, b)
			return readDenseRange(getItemCount(), getItem, a, b)
		end,
		subscribe = subscribe,
	}
end

return createTranslatedDataSource