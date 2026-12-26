local function applySplice(data, list, list2, p: number, count: number, items)
	local difference = #list - p - count
	local count2 = #list2 - p - count
	if difference > 0 then
		data.remove(p + 1, difference)
	end
	for i = 1, count2 do
		data.insert(p + i, list2[p + i])
	end
	if items ~= nil then
		for _, item in items do
			data.setItem(item, list2[item])
		end
	end
	for i = 0, count - 1 do
		local difference2 = #list2 - i
		local index = #list - i
		if list[index] ~= list2[difference2] then
			data.setItem(difference2, list2[difference2])
		end
	end
end

local function reconcileSplice(data, list, list2, callback): boolean
	local len = #list
	local len2 = #list2
	local minLen = math.min(len, len2)
	local v = 0
	local list3
	while v < minLen do
		local v2 = v + 1
		local item = list[v2]
		local item2 = list2[v2]
		if item ~= item2 then
			if callback(item, v2) ~= callback(item2, v2) then
				break
			end
			if list3 == nil then
				list3 = {}
			end
			table.insert(list3, v2)
		end
		v = v2
	end
	local count = 0
	while count < minLen - v do
		local difference = len - count
		local difference2 = len2 - count
		if callback(list[difference], difference) ~= callback(list2[difference2], difference2) then
			break
		end
		count += 1
	end
	if v + count ~= minLen then
		return false
	end
	data.transaction(function()
		applySplice(data, list, list2, v, count, list3)
	end)
	return true
end

local function reconcileSnapshot(data, list, list2, callback)
	if reconcileSplice(data, list, list2, callback) then
		return
	end

	local list3 = table.create(#list)
	local list4 = table.create(#list2)
	local dict = {}
	local set = {}
	for k, item in list do
		local result = callback(item, k)
		if set[result] ~= nil then
			error(`DataSource.reconcileSnapshot: duplicate key "{result}"`, 2)
		end
		set[result] = true
		list3[k] = result
		dict[result] = item
	end
	table.clear(set)
	for k, item in list2 do
		local result = callback(item, k)
		if set[result] ~= nil then
			error(`DataSource.reconcileSnapshot: duplicate key "{result}"`, 2)
		end
		set[result] = true
		list4[k] = result
	end

	local flag = #list3 == #list4
	if flag then
		for _, item in list4 do
			if dict[item] == nil then
				flag = false
				break
			end
		end
	end

	local count = 0
	while count < math.min(#list3, #list4) and list3[count + 1] == list4[count + 1] do
		count += 1
	end
	local function updateRetainedValues()
		for k, item in list2 do
			if dict[list4[k]] ~= item then
				data.setItem(k, item)
			end
		end
	end

	data.transaction(function()
		if flag then
			local v = count + 1
			local index = table.find(list3, list4[v])
			local v2 = v
			local function matchesMove(index: number?, index2: number?): boolean
				if index == nil or index2 == nil then
					return false
				end
				local clone = table.clone(list3)
				local v = table.remove(clone, index)
				table.insert(clone, index2, v)
				for k, item in list4 do
					if clone[k] ~= item then
						return false
					end
				end
				return true
			end
			if not matchesMove(index, v2) then
				index = v
				v2 = table.find(list4, list3[v])
			end
			if matchesMove(index, v2) then
				data.moveItem(index, v2)
			else
				data.reorder(list4)
			end
			updateRetainedValues()
		else
			data.reset(list2)
		end
	end)
end

return reconcileSnapshot