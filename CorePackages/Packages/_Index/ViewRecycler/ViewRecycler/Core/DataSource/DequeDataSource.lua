local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local Types = require(ViewRecycler.Core.Types)

local ItemKeyRegistry = require(script.Parent.ItemKeyRegistry)
local MutationController = require(script.Parent.MutationController)
local readDenseRange = require(script.Parent.readDenseRange)

local function createDequeDataSource(options, callback)
	local options2 = options or {}
	local values = {}
	local keys = {}
	local itemKeyRegistry = ItemKeyRegistry.create(callback, "DataSource.deque")
	local rebuild = itemKeyRegistry.rebuild(options2)
	local capacity = math.max(8, #options2)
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
			capacity = capacity,
			head = head,
			count = count,
			keyRegistry = itemKeyRegistry.snapshot(),
		}
	end, function(data)
		values = data.values
		keys = data.keys
		capacity = data.capacity
		head = data.head
		count = data.count
		itemKeyRegistry.restore(data.keyRegistry)
	end)

	local function physical(x: number) -- 7 equivalent calls inferred from this helper
		return (head + x - 2) % capacity + 1
	end

	local function ensureCapacity(x: number)
		if capacity >= x then
			return
		end
		local scaledCapacity = capacity * 2
		while scaledCapacity < x do
			scaledCapacity *= 2
		end
		local list = {}
		local list2 = {}
		for i = 1, count do
			list[i] = values[physical(i)] -- inferred equivalent call
			list2[i] = keys[physical(i)] -- inferred equivalent call
		end
		values = list
		keys = list2
		capacity = scaledCapacity
		head = 1
	end

	local function claimMany(list, p: number)
		local claims = table.create(#list)
		local results = table.pack(pcall(function()
			for i, item in list do
				claims[i] = itemKeyRegistry.claim(item, p + i - 1)
			end
		end))
		if not results[1] then
			for _, claim in claims do
				itemKeyRegistry.release(claim)
			end
			error(results[2], 0)
		end
		return claims
	end

	local dequeDataSource
	dequeDataSource = {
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
			return readDenseRange(count, dequeDataSource.getItem, a, b)
		end,
		subscribe = mutationController.subscribe,
		transaction = mutationController.transaction,
	}

	function dequeDataSource.pushFront(p)
		dequeDataSource.pushFrontMany({ p })
	end

	function dequeDataSource.pushBack(p)
		dequeDataSource.pushBackMany({ p })
	end

	function dequeDataSource.pushFrontMany(list)
		local len = #list
		if len == 0 then
			return
		end
		local v = count
		local keys2 = claimMany(list, 1)
		ensureCapacity(count + len)
		head = (head - len - 1) % capacity + 1
		for i, item in list do
			local index = (head + i - 2) % capacity + 1
			values[index] = item
			keys[index] = keys2[i]
		end
		count += len
		mutationController.emit({ type = DataSourceChangeType.Insert, index = 1, keys = keys2 }, v)
	end

	function dequeDataSource.pushBackMany(list)
		local len = #list
		if len == 0 then
			return
		end
		local v = count
		local keys2 = claimMany(list, count + 1)
		ensureCapacity(count + len)
		for i, item in list do
			local key = physical(count + i) -- inferred equivalent call
			values[key] = item
			keys[key] = keys2[i]
		end
		count += len
		mutationController.emit({ type = DataSourceChangeType.Insert, index = v + 1, keys = keys2 }, v)
	end

	function dequeDataSource.popFront()
		if count == 0 then
			return nil
		end
		local v = count
		local value = values[head]
		values[head] = nil
		local key = keys[head]
		keys[head] = nil
		itemKeyRegistry.release(key)
		head = head % capacity + 1
		count -= 1
		mutationController.emit({ type = DataSourceChangeType.Remove, index = 1, keys = { key } }, v)
		return value
	end

	function dequeDataSource.popBack()
		if count == 0 then
			return nil
		end
		local index = count
		local key = physical(count) -- inferred equivalent call
		local value = values[key]
		values[key] = nil
		local key2 = keys[key]
		keys[key] = nil
		itemKeyRegistry.release(key2)
		count -= 1
		mutationController.emit({ type = DataSourceChangeType.Remove, index = index, keys = { key2 } }, index)
		return value
	end

	function dequeDataSource.setItem(p: number, item)
		local v = count
		assert(p >= 1 and p <= v, "DataSource.deque: setItem index out of range")
		local key = physical(p) -- inferred equivalent call
		local key2 = keys[key]
		itemKeyRegistry.assertPreserved(key2, item, p)
		values[key] = item
		mutationController.emit({ type = DataSourceChangeType.Update, keys = { key2 } }, v)
	end

	return dequeDataSource
end

return createDequeDataSource