local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local Types = require(ViewRecycler.Core.Types)
local createEvent = require(ViewRecycler.Internal.createEvent)
local readDenseRange = require(script.Parent.readDenseRange)

local function createMapDataSource(props, callback)
	local dict = {}
	local event = createEvent()
	local count = 0
	local fn

	local function getItem(index: number)
		local item = props.getItem(index)
		if count == 0 then
			return callback(item, index)
		end
		local itemKey = props.getItemKey(index)
		local entry = dict[itemKey]
		if entry ~= nil and entry.input == item and entry.index == index then
			return entry.output
		end
		local output = callback(item, index)
		dict[itemKey] = {
			input = item,
			index = index,
			output = output,
		}
		return output
	end

	local function connectChild() -- 1 equivalent call inferred from this helper
		fn = props.subscribe(function(data)
			for _, change in data.changes do
				if change.type == DataSourceChangeType.Reset then
					dict = {}
					break
				elseif change.type == DataSourceChangeType.Update or change.type == DataSourceChangeType.Remove then
					local keys
					if change.type == DataSourceChangeType.Update then
						keys = change.keys
					else
						keys = change.keys
					end
					for _, key in keys do
						dict[key] = nil
					end
				end
			end
			event.fire({
				changes = data.changes,
				previousItemCount = data.previousItemCount,
				itemCount = data.itemCount,
			})
		end)
	end

	local function subscribe(callback)
		if count == 0 then
			dict = {}
			connectChild() -- inferred equivalent call
		end
		count += 1
		local fn2 = event.connect(callback)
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
				dict = {}
			end
		end
	end

	return {
		getItemCount = props.getItemCount,
		getItem = getItem,
		getItemKey = props.getItemKey,
		getItems = function(a, b)
			return readDenseRange(props.getItemCount(), getItem, a, b)
		end,
		subscribe = subscribe,
	}
end

return createMapDataSource