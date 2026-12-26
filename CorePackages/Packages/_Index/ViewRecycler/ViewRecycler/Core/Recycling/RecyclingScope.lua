local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact08
local ViewRecycler = script:FindFirstAncestor("ViewRecycler")
local Diagnostics = require(ViewRecycler.Core.Diagnostics)
local acquired = table.freeze({})

local function validCapacity(capacity: number?): boolean -- 1 equivalent call inferred from this helper
	return capacity == nil or capacity >= 0 and capacity % 1 == 0
end

local function appendChange(list, p, viewType, p2, p3, p4) -- 12 equivalent calls inferred from this helper
	table.insert(list, { p, viewType, p2, p3, p4 })
end

local function createRecyclingScope(p)
	local adapter = p.adapter
	local valuesByKey = {}
	local valuesByKey2 = {}
	local flag = false
	local flag2 = false
	local batch = adapter.batch or function(callback)
		callback()
	end

	local function poolFor(viewType)
		local value = valuesByKey[viewType]
		if value == nil then
			value = { viewType = viewType, items = {}, first = 1, last = 0 }
			valuesByKey[viewType] = value
		end
		return value
	end

	local function forget(key) -- 4 equivalent calls inferred from this helper
		valuesByKey2[key] = nil
	end

	local function notify(action, viewType, occupiedDelta, vacantDelta, totalDelta)
		if p.onPoolChanged ~= nil then
			p.onPoolChanged({
				action = action,
				viewType = viewType,
				occupiedDelta = occupiedDelta,
				vacantDelta = vacantDelta,
				totalDelta = totalDelta,
			})
		end
	end

	local function finalize(list, list2, list3, flag: boolean?)
		if
			(list == nil or #list == 0)
			and #list2 == 0
			and (list3 == nil or #list3 == 0 or adapter.onCreated == nil)
		then
			return true, nil
		end
		local message
		local function captureFailure(success: boolean, options) -- 4 equivalent calls inferred from this helper
			if not success and message == nil then
				message = options
			end
		end
		local results = table.pack(pcall(batch, function()
			if list ~= nil then
				for _, item in list do
					captureFailure(pcall(notify, item[1], item[2], item[3], item[4], item[5])) -- inferred equivalent call
				end
			end
			if flag ~= false and #list2 > 0 and adapter.onEvicted ~= nil then
				captureFailure(pcall(adapter.onEvicted, list2)) -- inferred equivalent call
			end
			for _, item in list2 do
				captureFailure(pcall(adapter.destroy, item)) -- inferred equivalent call
			end
			if list3 ~= nil and #list3 > 0 and adapter.onCreated ~= nil then
				captureFailure(pcall(adapter.onCreated, list3)) -- inferred equivalent call
			end
			if message ~= nil then
				error(message, 0)
			end
		end))
		return results[1], results[2]
	end

	local function trimPoolExcess(state, capacity: number, list, list2)
		while capacity < state.last - state.first + 1 do
			local item = state.items[state.first]
			state.items[state.first] = nil
			state.first += 1
			forget(item) -- inferred equivalent call
			table.insert(list, item)
			if list2 ~= nil then
				appendChange(list2, Diagnostics.PoolAction.Evict, state.viewType, 0, -1, -1) -- inferred equivalent call
			end
		end
	end

	local function uniformDirectReuse(releases, requests)
		local count = #releases
		if count == 0 or count ~= #requests then
			return nil
		end
		local viewType = requests[1].viewType
		for i = 2, count do
			if requests[i].viewType ~= viewType then
				return nil
			end
		end
		for i, release in releases do
			local value = valuesByKey2[release]
			if value == nil or not value.active then
				error("RecyclingScope: can only release an active view", 3)
			end
			if value.viewType ~= viewType then
				return nil
			end
			for j = 1, i - 1 do
				if releases[j] == release then
					error("RecyclingScope: cannot release one view more than once", 3)
				end
			end
		end

		local acquired = table.create(count)
		for i = 1, count do
			acquired[i] = releases[count - i + 1]
		end
		return {
			acquired = acquired,
			releasedCount = 0,
		}
	end

	local evictDestroyedVacancies
	if FFlagViewRecyclerReact084 then
		function evictDestroyedVacancies(requests)
			local isDestroyed = adapter.isDestroyed
			if isDestroyed == nil or #requests == 0 then
				return
			end
			local list = {}
			local list2 = if p.onPoolChanged ~= nil then {} else nil
			local viewTypeSet = {}
			for _, request in requests do
				local value = valuesByKey[request.viewType]
				if value == nil or viewTypeSet[request.viewType] then
					continue
				end
				viewTypeSet[request.viewType] = true
				local first = value.first
				for i = value.first, value.last do
					local item = value.items[i]
					value.items[i] = nil
					if isDestroyed(item) then
						forget(item) -- inferred equivalent call
						table.insert(list, item)
						if list2 ~= nil then
							appendChange(list2, Diagnostics.PoolAction.Evict, value.viewType, 0, -1, -1) -- inferred equivalent call
						end
					else
						value.items[first] = item
						first += 1
					end
				end
				value.last = first - 1
			end
			if #list > 0 then
				flag2 = true
				local success, message = finalize(list2, list, nil)
				flag2 = false
				if not success then
					error(message, 0)
				end
			end
		end
	end

	local releaseSet = {}
	local byViewType = {}

	local function exchangeWithoutCreation(releases, requests, list)
		if #requests == 0 then
			for _, release in releases do
				local value = valuesByKey2[release]
				if value == nil or not value.active then
					table.clear(releaseSet)
					error("RecyclingScope: can only release an active view", 3)
				end
				if releaseSet[release] then
					table.clear(releaseSet)
					error("RecyclingScope: cannot release one view more than once", 3)
				end
				releaseSet[release] = true
			end
			table.clear(releaseSet)
			for _, release in releases do
				local value = valuesByKey2[release]
				value.active = false
				local pool = value.pool
				pool.last += 1
				pool.items[pool.last] = release
				if list ~= nil then
					appendChange(list, Diagnostics.PoolAction.Release, value.viewType, -1, 1, 0) -- inferred equivalent call
				end
			end
			return {
				acquired = acquired,
				releasedCount = #releases,
			}
		end
		if #releases ~= 0 then
			return nil
		end
		local flag = true
		for _, request in requests do
			local viewType = request.viewType
			local v = byViewType[viewType]
			if v == nil then
				local value = valuesByKey[viewType]
				v = if value == nil then 0 else value.last - value.first + 1
			end
			if v == 0 then
				flag = false
				break
			end
			byViewType[viewType] = v - 1
		end
		table.clear(byViewType)
		if not flag then
			return nil
		end
		local acquired2 = table.create(#requests)
		for k, request in requests do
			local value = valuesByKey[request.viewType]
			local item = value.items[value.last]
			value.items[value.last] = nil
			value.last -= 1
			valuesByKey2[item].active = true
			acquired2[k] = item
			if list ~= nil then
				appendChange(list, Diagnostics.PoolAction.Acquire, request.viewType, 1, -1, 0) -- inferred equivalent call
			end
		end
		return {
			acquired = acquired2,
			releasedCount = 0,
		}
	end

	local function bind(data)
		assert(not flag, "RecyclingScope: cannot bind after disposal")
		assert(not flag2, "RecyclingScope: cannot bind reentrantly")
		assert(validCapacity(data.capacity), "RecyclingScope: capacity must be a non-negative integer") -- inferred equivalent call
		local releases = data.releases
		local requests = data.requests
		local v, v2

		if FFlagViewRecyclerReact084 then
			v = nil
			if adapter.isDestroyed ~= nil then
				for _, release in releases do
					if adapter.isDestroyed(release) then
						local v3 = v or {}
						v3[release] = true
						v = v3
					end
				end
			end
			v2 = if v == nil then uniformDirectReuse(releases, requests) else nil
		else
			v = nil
			if FFlagViewRecyclerReact08 then
				v = nil
				if adapter.isDestroyed ~= nil then
					for _, release in releases do
						if adapter.isDestroyed(release) then
							local v3 = v or {}
							v3[release] = true
							v = v3
						end
					end
				end
				v2 = if v == nil then uniformDirectReuse(releases, requests) else nil
			else
				v2 = uniformDirectReuse(releases, requests)
			end
		end
		if v2 ~= nil then
			local capacity = data.capacity
			if capacity ~= nil then
				local list = {}
				local list2 = if p.onPoolChanged ~= nil then {} else nil
				for _, value in valuesByKey do
					trimPoolExcess(value, capacity, list, list2)
				end
				if #list > 0 then
					flag2 = true
					local success, message = finalize(list2, list, nil)
					flag2 = false
					if not success then
						error(message, 0)
					end
				end
			end
			return v2
		end

		if FFlagViewRecyclerReact084 then
			evictDestroyedVacancies(requests)
		end
		local list = if p.onPoolChanged ~= nil then {} else nil

		local v3
		if FFlagViewRecyclerReact084 then
			v3 = if v == nil then exchangeWithoutCreation(releases, requests, list) else nil
		elseif FFlagViewRecyclerReact08 then
			v3 = if v == nil then exchangeWithoutCreation(releases, requests, list) else nil
		else
			v3 = exchangeWithoutCreation(releases, requests, list)
		end

		if v3 ~= nil then
			local v4 = acquired
			local capacity = data.capacity
			if capacity ~= nil then
				v4 = {}
				for _, value in valuesByKey do
					trimPoolExcess(value, capacity, v4, list)
				end
			end
			flag2 = true
			local success, message = finalize(list, v4, nil)
			flag2 = false
			if not success then
				error(message, 0)
			end
			return v3
		end
		flag2 = true
		local byViewType = {}
		local releaseSet = {}
		for _, release in releases do
			local value = valuesByKey2[release]
			if value == nil or not value.active then
				flag2 = false
				error("RecyclingScope: can only release an active view", 2)
			end
			if releaseSet[release] then
				flag2 = false
				error("RecyclingScope: cannot release one view more than once", 2)
			end
			releaseSet[release] = true

			if if FFlagViewRecyclerReact084 then v ~= nil and v[release] else FFlagViewRecyclerReact08 then
				if FFlagViewRecyclerReact084 then
					continue
				end
				if v ~= nil and v[release] then
					continue
				end
			end

			local list2 = byViewType[value.viewType]
			if list2 == nil then
				list2 = {}
				byViewType[value.viewType] = list2
			end
			table.insert(list2, release)
		end

		local byViewType2 = {}
		local dict = {}
		local set = {}
		local set2 = {}
		local valuesByKey3 = {}
		local set3 = {}
		local success, result = pcall(function()
			for k, request in requests do
				local list = byViewType[request.viewType]
				local v = if list ~= nil then table.remove(list) else nil
				if v ~= nil then
					dict[k] = v
					set2[v] = true
				else
					local v4 = byViewType2[request.viewType]
					if v4 == nil then
						local value = valuesByKey[request.viewType]
						v4 = if value == nil then 0 else value.last - value.first + 1
					end
					if v4 > 0 then
						byViewType2[request.viewType] = v4 - 1
						set[k] = true
					else
						byViewType2[request.viewType] = 0
						local result = adapter.create(request.viewType)
						assert(
							valuesByKey2[result] == nil and not set3[result],
							"RecyclingScope: create must return a new view"
						)

						set3[result] = true
						valuesByKey3[k] = result
					end
				end
			end
		end)
		if not success then
			finalize(nil, valuesByKey3, nil, false)
			flag2 = false
			error(result, 0)
		end

		local state = {
			acquired = if #requests == 0 then acquired else table.create(#requests),
			releasedCount = 0,
		}
		local list2 = if p.onPoolChanged ~= nil then {} else nil
		local releases2 = {}

		for _, release in releases do
			if FFlagViewRecyclerReact084 then
				if v ~= nil and v[release] then
					local value = valuesByKey2[release]
					forget(release) -- inferred equivalent call

					table.insert(releases2, release)
					if list2 ~= nil then
						appendChange(list2, Diagnostics.PoolAction.Evict, value.viewType, -1, 0, -1) -- inferred equivalent call
					end
				elseif not set2[release] then
					local value = valuesByKey2[release]
					value.active = false
					local pool = value.pool
					pool.last += 1
					pool.items[pool.last] = release
					state.releasedCount += 1
					if list2 ~= nil then
						appendChange(list2, Diagnostics.PoolAction.Release, value.viewType, -1, 1, 0) -- inferred equivalent call
					end
				end
			elseif FFlagViewRecyclerReact08 then
				if v ~= nil and v[release] then
					local value = valuesByKey2[release]
					forget(release) -- inferred equivalent call

					table.insert(releases2, release)
					if list2 ~= nil then
						appendChange(list2, Diagnostics.PoolAction.Evict, value.viewType, -1, 0, -1) -- inferred equivalent call
					end
				elseif not set2[release] then
					local value = valuesByKey2[release]
					value.active = false
					local pool = value.pool
					pool.last += 1
					pool.items[pool.last] = release
					state.releasedCount += 1
					if list2 ~= nil then
						appendChange(list2, Diagnostics.PoolAction.Release, value.viewType, -1, 1, 0) -- inferred equivalent call
					end
				end
			elseif not set2[release] then
				local value = valuesByKey2[release]
				value.active = false
				local pool = value.pool
				pool.last += 1
				pool.items[pool.last] = release
				state.releasedCount += 1
				if list2 ~= nil then
					appendChange(list2, Diagnostics.PoolAction.Release, value.viewType, -1, 1, 0) -- inferred equivalent call
				end
			end
		end

		for k, request in requests do
			local v4 = dict[k]
			if v4 == nil and set[k] then
				local value = valuesByKey[request.viewType]
				v4 = value.items[value.last]
				value.items[value.last] = nil
				value.last -= 1
				valuesByKey2[v4].active = true
				if list2 ~= nil then
					appendChange(list2, Diagnostics.PoolAction.Acquire, request.viewType, 1, -1, 0) -- inferred equivalent call
				end
			elseif v4 == nil then
				v4 = valuesByKey3[k]
				valuesByKey2[v4] = {
					viewType = request.viewType,
					pool = poolFor(request.viewType),
					active = true,
				}
				if list2 ~= nil then
					appendChange(list2, Diagnostics.PoolAction.Create, request.viewType, 1, 0, 1) -- inferred equivalent call
				end
			end
			table.insert(state.acquired, v4)
		end

		local capacity = data.capacity
		if capacity ~= nil then
			for _, value in valuesByKey do
				trimPoolExcess(value, capacity, releases2, list2)
			end
		end

		local list3 = {}
		for _, value in valuesByKey3 do
			table.insert(list3, value)
		end
		local success2, message = finalize(list2, releases2, list3)
		flag2 = false
		if not success2 then
			error(message, 0)
		end
		return state
	end

	return {
		bind = bind,
		dispose = function()
			if flag then
				return
			end
			assert(not flag2, "RecyclingScope: cannot dispose during bind")
			flag = true
			local keys = {}
			local list = if p.onPoolChanged ~= nil then {} else nil
			for key, value in valuesByKey2 do
				table.insert(keys, key)
				if list ~= nil then
					table.insert(list, {
						viewType = value.viewType,
						occupied = value.active,
					})
				end
			end
			table.clear(valuesByKey2)
			table.clear(valuesByKey)
			local list2 = if list ~= nil then table.create(#keys) else nil
			if list2 ~= nil then
				for _, item in list do
					appendChange( -- inferred equivalent call
						list2,
						Diagnostics.PoolAction.Evict,
						item.viewType,
						if item.occupied then -1 else 0,
						if item.occupied then 0 else -1,
						-1
					)
				end
			end

			local success, message = finalize(list2, keys, nil)
			if not success then
				error(message, 0)
			end
		end,
	}
end

return createRecyclingScope