local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local Types = require(ViewRecycler.Core.Types)

local TranslatedDataSource = require(script.Parent.TranslatedDataSource)

local function reversedKeys(keys) -- 4 equivalent calls inferred from this helper
	local result = table.create(#keys)
	for i, key in keys do
		result[#keys - i + 1] = key
	end
	return result
end

local function createReverseDataSource(props)
	return TranslatedDataSource(props.getItemCount, function(x)
		return props.getItem(props.getItemCount() - x + 1)
	end, function(x)
		return props.getItemKey(props.getItemCount() - x + 1)
	end, function(callback)
		return props.subscribe(function(data)
			local previousItemCount = data.previousItemCount
			local changes = {}
			for _, change in data.changes do
				if change.type == DataSourceChangeType.Insert then
					table.insert(changes, {
						type = DataSourceChangeType.Insert,
						index = previousItemCount - change.index + 2,
						keys = reversedKeys(change.keys), -- inferred equivalent call
					})
					previousItemCount += #change.keys
				elseif change.type == DataSourceChangeType.Remove then
					table.insert(changes, {
						type = DataSourceChangeType.Remove,
						index = previousItemCount - change.index - #change.keys + 2,
						keys = reversedKeys(change.keys), -- inferred equivalent call
					})
					previousItemCount -= #change.keys
				elseif change.type == DataSourceChangeType.Update then
					table.insert(changes, {
						type = DataSourceChangeType.Update,
						keys = table.clone(change.keys),
					})
				elseif change.type == DataSourceChangeType.Move then
					table.insert(changes, {
						type = DataSourceChangeType.Move,
						fromIndex = previousItemCount - change.fromIndex + 1,
						toIndex = previousItemCount - change.toIndex + 1,
						key = change.key,
					})
				elseif change.type == DataSourceChangeType.Reorder then
					local keys = reversedKeys(change.keys) -- inferred equivalent call
					table.insert(changes, { type = DataSourceChangeType.Reorder, keys = keys })
				elseif change.type == DataSourceChangeType.Reset then
					local keys = reversedKeys(change.keys) -- inferred equivalent call
					table.insert(changes, { type = DataSourceChangeType.Reset, keys = keys })
					previousItemCount = #keys
				end
			end
			callback({
				changes = changes,
				previousItemCount = data.previousItemCount,
				itemCount = data.itemCount,
			})
		end)
	end)
end

return createReverseDataSource