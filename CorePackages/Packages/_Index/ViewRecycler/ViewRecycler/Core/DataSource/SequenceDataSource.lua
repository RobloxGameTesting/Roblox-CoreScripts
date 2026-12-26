local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local Types = require(ViewRecycler.Core.Types)

local ItemKeyRegistry = require(script.Parent.ItemKeyRegistry)
local MutationController = require(script.Parent.MutationController)

local function createSequenceDataSource(options, callback)
	local values = table.clone(options or {})
	local itemKeyRegistry = ItemKeyRegistry.create(callback, "DataSource.sequence")
	local keys = itemKeyRegistry.rebuild(values)

	local list = {}
	local count = 0

	local function record(p) -- 7 equivalent calls inferred from this helper
		if count > 0 then
			table.insert(list, p)
		end
	end

	local function undo(data)
		local kind = data.kind
		if kind == "insert" then
			table.remove(values, data.index)
			table.remove(keys, data.index)
			itemKeyRegistry.release(data.key)
		elseif kind == "remove" then
			for i, key in data.keys do
				table.insert(values, data.index + i - 1, data.values[i])
				table.insert(keys, data.index + i - 1, key)
				itemKeyRegistry.adopt(key)
			end
		elseif kind == "set" then
			values[data.index] = data.value
		elseif kind == "move" then
			local v = table.remove(values, data.toIndex)
			local key = table.remove(keys, data.toIndex)
			table.insert(values, data.fromIndex, v)
			table.insert(keys, data.fromIndex, key)
		else
			values = data.values
			keys = data.keys
			if data.keyRegistry ~= nil then
				itemKeyRegistry.restore(data.keyRegistry)
			end
		end
	end

	local function closeTransaction() -- 1 equivalent call inferred from this helper
		count -= 1
		if count == 0 then
			table.clear(list)
		end
	end

	local mutationController = MutationController(function()
		return #values
	end, function()
		count += 1
		return #list
	end, function(x)
		for i = #list, x + 1, -1 do
			undo(list[i])
			list[i] = nil
		end
		closeTransaction() -- inferred equivalent call
	end, closeTransaction)

	local sequenceDataSource = {
		getItemCount = function()
			return #values
		end,
		getItem = function(key)
			return values[key]
		end,
		getItemKey = function(key)
			return keys[key]
		end,
		getItems = function(a, b)
			return table.move(values, a, b, 1, {})
		end,
		subscribe = mutationController.subscribe,
		transaction = mutationController.transaction,
	}

	function sequenceDataSource.append(p)
		sequenceDataSource.insert(#values + 1, p)
	end

	function sequenceDataSource.prepend(p)
		sequenceDataSource.insert(1, p)
	end

	function sequenceDataSource.insert(index: number, value)
		local len = #values
		assert(index >= 1 and index <= len + 1, "DataSource.sequence: insert index out of range")
		local key = itemKeyRegistry.claim(value, index)
		table.insert(values, index, value)
		table.insert(keys, index, key)
		record({ kind = "insert", index = index, key = key }) -- inferred equivalent call
		mutationController.emit({ type = DataSourceChangeType.Insert, index = index, keys = { key } }, len)
	end

	function sequenceDataSource.remove(index: number, value: number?)
		local len = #values
		local count = value or 1
		assert(count > 0 and index >= 1 and index + count - 1 <= len, "DataSource.sequence: remove range out of range")

		local keys2 = table.create(count)
		local values2 = table.create(count)
		for i = 1, count do
			values2[i] = table.remove(values, index)
			local key = table.remove(keys, index)
			keys2[i] = key
			itemKeyRegistry.release(key)
		end
		record({ kind = "remove", index = index, keys = keys2, values = values2 }) -- inferred equivalent call
		mutationController.emit({ type = DataSourceChangeType.Remove, index = index, keys = keys2 }, len)
	end

	function sequenceDataSource.setItem(index: number, item)
		local len = #values
		assert(index >= 1 and index <= len, "DataSource.sequence: setItem index out of range")
		local key = keys[index]
		itemKeyRegistry.assertPreserved(key, item, index)
		record({ kind = "set", index = index, value = values[index] }) -- inferred equivalent call
		values[index] = item
		mutationController.emit({ type = DataSourceChangeType.Update, keys = { key } }, len)
	end

	function sequenceDataSource.moveItem(fromIndex: number, toIndex: number)
		local len = #values
		assert(fromIndex >= 1 and fromIndex <= len, "DataSource.sequence: moveItem source index out of range")

		assert(toIndex >= 1 and toIndex <= len, "DataSource.sequence: moveItem destination index out of range")

		if fromIndex == toIndex then
			return
		end
		local v = table.remove(values, fromIndex)
		local key = table.remove(keys, fromIndex)
		table.insert(values, toIndex, v)
		table.insert(keys, toIndex, key)
		record({ kind = "move", fromIndex = fromIndex, toIndex = toIndex }) -- inferred equivalent call
		mutationController.emit({
			type = DataSourceChangeType.Move,
			fromIndex = fromIndex,
			toIndex = toIndex,
			key = key,
		}, len)
	end

	function sequenceDataSource.reorder(list)
		local count = #values
		assert(#list == count, "DataSource.sequence: reorder must contain every key")
		local dict = {}
		for k, key in keys do
			dict[key] = values[k]
		end
		local list2 = table.create(count)
		local keys2 = table.create(count)
		local set = {}
		for k, key in list do
			assert(dict[key] ~= nil and set[key] == nil, "DataSource.sequence: reorder must contain every key once")

			set[key] = true
			list2[k] = dict[key]
			keys2[k] = key
		end
		record({ kind = "replace", values = values, keys = keys }) -- inferred equivalent call
		values = list2
		keys = keys2
		mutationController.emit({ type = DataSourceChangeType.Reorder, keys = table.clone(keys2) }, count)
	end

	function sequenceDataSource.replaceItems(index: number, p: number, list)
		assert(index >= 1 and p >= index and p <= #values, "DataSource.sequence: replaceItems range out of range")

		mutationController.transaction(function()
			sequenceDataSource.remove(index, p - index + 1)
			if #list == 0 then
				return
			end

			local len = #values
			record({ kind = "replace", values = values, keys = keys, keyRegistry = itemKeyRegistry.snapshot() }) -- inferred equivalent call
			local keys2 = table.create(#list)
			for i, item in list do
				keys2[i] = itemKeyRegistry.claim(item, index + i - 1)
			end

			local list2 = table.create(len + #list)
			local list3 = table.create(len + #list)
			if index > 1 then
				table.move(values, 1, index - 1, 1, list2)
				table.move(keys, 1, index - 1, 1, list3)
			end
			for i, item in list do
				local index2 = index + i - 1
				list2[index2] = item
				list3[index2] = keys2[i]
			end
			if index <= len then
				table.move(values, index, len, index + #list, list2)
				table.move(keys, index, len, index + #list, list3)
			end
			values = list2
			keys = list3
			mutationController.emit({
				type = DataSourceChangeType.Insert,
				index = index,
				keys = keys2,
			}, len)
		end)
	end

	function sequenceDataSource.reset(p)
		local len = #values
		local clone = table.clone(p)
		local keyRegistry = if count > 0 then itemKeyRegistry.snapshot() else nil
		local keys2 = itemKeyRegistry.rebuild(clone)
		record({ kind = "replace", values = values, keys = keys, keyRegistry = keyRegistry }) -- inferred equivalent call
		values = clone
		keys = keys2
		mutationController.emit({ type = DataSourceChangeType.Reset, keys = table.clone(keys2) }, len)
	end

	return sequenceDataSource
end

return createSequenceDataSource