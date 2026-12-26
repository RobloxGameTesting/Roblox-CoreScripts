local Types = require(script.Parent.Types)

local AnimationAutoplayRules = {}

function AnimationAutoplayRules.groupIntoRows(items)
	local byGroupId = {}
	local groupIds = {}
	for _, item in items do
		local list = byGroupId[item.groupId]
		if list == nil then
			list = {}
			byGroupId[item.groupId] = list
			table.insert(groupIds, item.groupId)
		end
		table.insert(list, item)
	end

	local states = {}
	for _, groupId in groupIds do
		local list = byGroupId[groupId]
		table.sort(list, function(a, b)
			return if a.y == b.y then a.x < b.x else a.y < b.y
		end)

		local list2 = {}
		local y = -math.huge

		for _, item in list do
			if item.isCarousel and #list2 > 0 then
				table.insert(list2[#list2], item)
			elseif item.y > y + item.height / 2 then
				y = item.y
				table.insert(list2, { item })
			else
				table.insert(list2[#list2], item)
			end
		end

		for _, list3 in list2 do
			table.sort(list3, function(a, b)
				return a.x < b.x
			end)
			local state = {
				keys = {},
				top = math.huge,
				isFullyVisible = true,
				visibleHeight = 0,
			}
			for _, item in list3 do
				table.insert(state.keys, item.key)
				state.top = math.min(state.top, item.y)
				state.visibleHeight = math.max(state.visibleHeight, item.visibleHeight)
				if item.visibleHeight < item.height - 1 then
					state.isFullyVisible = false
				end
			end
			table.insert(states, state)
		end
	end

	table.sort(states, function(a, b)
		return a.top < b.top
	end)
	return states
end

function AnimationAutoplayRules.pickRow(items)
	local foundItem
	for _, item in items do
		if item.isFullyVisible then
			return item
		end
		if foundItem == nil or item.visibleHeight > foundItem.visibleHeight then
			foundItem = item
		end
	end
	return foundItem
end

function AnimationAutoplayRules.nextInRow(list, p: string?)
	if #list == 0 then
		return nil
	end
	local index = if p then table.find(list, p) else nil
	if index == nil then
		return list[1]
	end
	return list[index % #list + 1]
end

function AnimationAutoplayRules.chooseActiveKey(data)
	if data.inputMode ~= "Touch" then
		return nil, nil
	end
	if data.selectedKey then
		return data.selectedKey, "Selected"
	end
	local row = data.row
	if row == nil or #row == 0 then
		return nil, nil
	end
	if data.rowCurrentKey and table.find(row, data.rowCurrentKey) then
		return data.rowCurrentKey, "Row"
	end
	return row[1], "Row"
end

return AnimationAutoplayRules