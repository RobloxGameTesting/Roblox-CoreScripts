local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local Types = require(ViewRecycler.Core.Types)

local ItemKeyRegistry = require(script.Parent.ItemKeyRegistry)
local MutationController = require(script.Parent.MutationController)
local readDenseRange = require(script.Parent.readDenseRange)

local function createRingBufferDataSource(index: number, options, callback)
	assert(index > 0 and index % 1 == 0, "DataSource.ringBuffer: capacity must be a positive integer")
	local options2 = options or {}
	assert(index >= #options2, "DataSource.ringBuffer: initial values exceed capacity")
	local values = {}
	local keys = {}
	local itemKeyRegistry = ItemKeyRegistry.create(callback, "DataSource.ringBuffer")
	local rebuild = itemKeyRegistry.rebuild(options2)
	local head = 1
	local count = #options2
	for k, option in options2 do
		values[k] = option
		keys[k] = rebuild[k]
	end

	local mutationController = MutationController(function()
		return count
	end, function()
		return {
			values = table.clone(values),
			keys = table.clone(keys),
			head = head,
			count = count,
			keyRegistry = itemKeyRegistry.snapshot(),
		}
	end, function(data)
		values = data.values
		keys = data.keys
		head = data.head
		count = data.count
		itemKeyRegistry.restore(data.keyRegistry)
	end)

	local function physical(x: number) -- 3 equivalent calls inferred from this helper
		return (head + x - 2) % index + 1
	end

	local ringBufferDataSource
	ringBufferDataSource = {
		getItemCount = function()
			return count
		end,
		getItem = function(p)
			return values[physical(p)] -- inferred equivalent call
		end,
		getItemKey = function(p)
			return keys[physical(p)] -- inferred equivalent call
		end,
		getItems = function(a, b)
			return readDenseRange(count, ringBufferDataSource.getItem, a, b)
		end,
		subscribe = mutationController.subscribe,
		transaction = mutationController.transaction,
	}

	function ringBufferDataSource.push(p)
		local v = count
		if count == index then
			local currentHead = head
			local key = keys[currentHead]
			local key2 = itemKeyRegistry.replace(key, p, index)
			values[currentHead] = p
			keys[currentHead] = key2
			head = head % index + 1
			mutationController.emitMany({
				{ type = DataSourceChangeType.Remove, index = 1, keys = { key } },
				{ type = DataSourceChangeType.Insert, index = index, keys = { key2 } },
			}, v)
			return
		end

		local key = itemKeyRegistry.claim(p, count + 1)
		local key2 = physical(count + 1) -- inferred equivalent call
		values[key2] = p
		keys[key2] = key
		count += 1
		mutationController.emit({ type = DataSourceChangeType.Insert, index = count, keys = { key } }, v)
	end

	function ringBufferDataSource.clear()
		local v = count
		if v == 0 then
			return
		end
		values = {}
		keys = {}
		itemKeyRegistry.clear()
		head = 1
		count = 0
		mutationController.emit({ type = DataSourceChangeType.Reset, keys = {} }, v)
	end

	return ringBufferDataSource
end

return createRingBufferDataSource