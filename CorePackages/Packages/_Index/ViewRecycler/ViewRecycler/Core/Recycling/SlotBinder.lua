local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact08
local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local RecyclingScope = require(ViewRecycler.Core.Recycling.RecyclingScope)

local v = table.freeze({})

local v2 = table.freeze({
	entered = v,
	updated = v,
	departed = v,
})

local function createSlotBinder(options)
	local recyclingScope = options.recyclingScope
	local prepareDesiredAssignment = options.prepareDesiredAssignment

	local name

	if FFlagViewRecyclerReact084 then
		name = options.name or "SlotBinder"
	else
		name = nil
		if FFlagViewRecyclerReact08 then
			name = options.name or "SlotBinder"
		end
	end
	local valuesByKey = {}
	local byViewType = {}
	local flag = false

	local set = {}
	local set2 = {}
	local viewSet = {}

	local makeAssignment = if FFlagViewRecyclerReact084 then function(p)
			if prepareDesiredAssignment ~= nil then
				local result = prepareDesiredAssignment(p)
				return table.freeze({ key = result.key, value = result.value })
			end
			return table.freeze({ key = p.key, value = p.value })
		end
		elseif FFlagViewRecyclerReact08 then function(p)
			if prepareDesiredAssignment ~= nil then
				local result = prepareDesiredAssignment(p)
				return table.freeze({ key = result.key, value = result.value })
			end
			return table.freeze({ key = p.key, value = p.value })
		end
		else function(key: string, value)
			if prepareDesiredAssignment ~= nil then
				local result = prepareDesiredAssignment({ key = key, value = value })
				return table.freeze({ key = result.key, value = result.value })
			end
			return table.freeze({ key = key, value = value })
		end

	local function requestFor(viewType) -- 1 equivalent call inferred from this helper
		local v = byViewType[viewType]
		if v == nil then
			v = table.freeze({ viewType = viewType })
			byViewType[viewType] = v
		end
		return v
	end

	local function apply(keys, list)
		assert(not flag, "SlotBinder: cannot apply after destruction")
		local releases = {}
		local flag2 = false
		for _, key in keys do
			local value = valuesByKey[key]
			if value ~= nil then
				table.insert(releases, value.view)
				set[key] = true
				flag2 = true
			end
		end

		local requests = {}
		local list2 = {}
		local list3
		local flag3 = #list > 1
		for _, item in list do
			local key = item.key
			if flag3 then
				if set2[key] then
					table.clear(set2)
					table.clear(set)
					error(
						if FFlagViewRecyclerReact084 then `{name}: duplicate key "{key}"` elseif FFlagViewRecyclerReact08 then `{name}: duplicate key "{key}"` else `Virtualizer: duplicate key "{key}"`,
						0
					)
				end
				set2[key] = true
			end
			local value = valuesByKey[key]
			local flag4 = value ~= nil and not (flag2 and set[key])
			if flag4 and value.viewType == item.viewType then
				if item.changed or value.value ~= item.value then
					list3 = list3 or {}
					table.insert(list3, item)
				end
			else
				if flag4 then
					table.insert(releases, value.view)
				end
				table.insert(list2, item)
				table.insert(requests, requestFor(item.viewType)) -- inferred equivalent call
			end
		end
		if flag3 then
			table.clear(set2)
		end

		if #releases == 0 and #requests == 0 and list3 == nil then
			return v2
		end

		local views = v
		if #releases > 0 or #requests > 0 then
			local success, result = pcall(recyclingScope.bind, { releases = releases, requests = requests })
			if not success then
				table.clear(set)
				error(result, 0)
			end
			views = result.acquired
		end

		if flag2 then
			for k in set do
				valuesByKey[k] = nil
			end
			table.clear(set)
		end

		local flag4 = #releases > 0 and #list2 > 0
		for k, item in list2 do
			local view = views[k]

			item.view = view

			if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
				item.assignment = makeAssignment(item)
			else
				item.assignment = makeAssignment(item.key, item.value)
			end

			valuesByKey[item.key] = item
			if flag4 then
				viewSet[view] = true
			end
		end

		local updated = v
		if list3 ~= nil then
			updated = table.create(#list3)
			for k, item in list3 do
				local value = valuesByKey[item.key]
				value.value = item.value

				if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
					value.assignment = makeAssignment(item)
				else
					value.assignment = makeAssignment(item.key, item.value)
				end

				updated[k] = value
			end
		end

		local departed = v
		if #releases > 0 then
			if flag4 then
				departed = {}
				for _, release in releases do
					if not viewSet[release] then
						table.insert(departed, release)
					end
				end
				table.clear(viewSet)
			else
				departed = releases
			end
		end

		return {
			entered = if #list2 == 0 then v else list2,
			updated = updated,
			departed = departed,
		}
	end

	local function releaseAll()
		local releases = {}
		for _, value in valuesByKey do
			table.insert(releases, value.view)
		end
		table.clear(valuesByKey)
		if #releases > 0 then
			recyclingScope.bind({ releases = releases, requests = {} })
		end
		return releases
	end

	return {
		apply = apply,
		sync = function(items)
			local set = {}
			for _, item in items do
				set[item.key] = true
			end
			local keys = {}
			for key in valuesByKey do
				if not set[key] then
					table.insert(keys, key)
				end
			end
			return apply(keys, items)
		end,
		get = function(key)
			return valuesByKey[key]
		end,
		releaseAll = function()
			assert(not flag, "SlotBinder: cannot release after destruction")
			return releaseAll()
		end,
		destroy = function()
			if flag then
				return
			end
			releaseAll()
			flag = true
		end,
	}
end

return createSlotBinder