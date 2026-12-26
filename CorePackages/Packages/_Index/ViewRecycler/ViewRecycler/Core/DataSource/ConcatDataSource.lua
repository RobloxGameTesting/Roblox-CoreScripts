local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local Types = require(ViewRecycler.Core.Types)

local KeyUtils = require(script.Parent.KeyUtils)
local TranslatedDataSource = require(script.Parent.TranslatedDataSource)

local function createConcatDataSource(...)
	local args = { ... }

	local function getItemCount()
		local itemCount = 0
		for _, arg in args do
			itemCount += arg.getItemCount()
		end
		return itemCount
	end

	local function resolve(p: number)
		for _, arg in args do
			if p <= arg.getItemCount() then
				return arg, p
			end
			p -= arg.getItemCount()
		end
		error("DataSource.concat: index out of range")
	end

	local translatedDataSource = TranslatedDataSource(getItemCount, function(p)
		local arg, v = resolve(p)
		return arg.getItem(v)
	end, function(p)
		local arg, v = resolve(p)
		return arg.getItemKey(v)
	end, function(callback)
		local valuesByKey = {}
		for k, arg in args do
			local itemKeys = table.create(arg.getItemCount())
			for i = 1, arg.getItemCount() do
				itemKeys[i] = arg.getItemKey(i)
			end
			valuesByKey[k] = itemKeys
		end
		local function collectAllKeys()
			local allKeys = {}
			for _, allKeys2 in valuesByKey do
				for _, allKey in allKeys2 do
					table.insert(allKeys, allKey)
				end
			end
			return allKeys
		end
		local function validateCurrentKeys() -- 1 equivalent call inferred from this helper
			KeyUtils.validateUnique(collectAllKeys(), "DataSource.concat")
		end
		local list = {}
		for i, arg in args do
			table.insert(
				list,
				arg.subscribe(function(p)
					local sum = 0
					for j = 1, i - 1 do
						sum += #valuesByKey[j]
					end
					local previousItemCount = 0
					for _, value in valuesByKey do
						previousItemCount += #value
					end
					local list = valuesByKey[i]
					local changes = {}
					for _, change in p.changes do
						if change.type == DataSourceChangeType.Insert then
							for j, key in change.keys do
								table.insert(list, change.index + j - 1, key)
							end
							table.insert(changes, {
								type = DataSourceChangeType.Insert,
								index = sum + change.index,
								keys = table.clone(change.keys),
							})
						elseif change.type == DataSourceChangeType.Remove then
							for _ = 1, #change.keys do
								table.remove(list, change.index)
							end
							table.insert(changes, {
								type = DataSourceChangeType.Remove,
								index = sum + change.index,
								keys = table.clone(change.keys),
							})
						elseif change.type == DataSourceChangeType.Update then
							table.insert(changes, {
								type = DataSourceChangeType.Update,
								keys = table.clone(change.keys),
							})
						elseif change.type == DataSourceChangeType.Move then
							local v = table.remove(list, change.fromIndex)
							table.insert(list, change.toIndex, v)
							table.insert(changes, {
								type = DataSourceChangeType.Move,
								fromIndex = sum + change.fromIndex,
								toIndex = sum + change.toIndex,
								key = change.key,
							})
						elseif change.type == DataSourceChangeType.Reorder then
							valuesByKey[i] = table.clone(change.keys)
							list = valuesByKey[i]
							table.insert(changes, { type = DataSourceChangeType.Reorder, keys = collectAllKeys() })
						elseif change.type == DataSourceChangeType.Reset then
							valuesByKey[i] = table.clone(change.keys)
							list = valuesByKey[i]
							table.insert(changes, { type = DataSourceChangeType.Reset, keys = collectAllKeys() })
						end
					end
					validateCurrentKeys() -- inferred equivalent call
					callback({
						changes = changes,
						previousItemCount = previousItemCount,
						itemCount = #collectAllKeys(),
					})
				end)
			)
		end

		return function()
			for _, item in list do
				item()
			end
		end
	end)

	local itemKeys = {}
	for i = 1, translatedDataSource.getItemCount() do
		itemKeys[i] = translatedDataSource.getItemKey(i)
	end
	KeyUtils.validateUnique(itemKeys, "DataSource.concat")
	return translatedDataSource
end

return createConcatDataSource