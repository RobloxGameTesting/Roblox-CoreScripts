local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local Signals = require(parent.Signals)
local Cryo = require(parent.Cryo)

local Types = require(Groups.Common.Types)
local GroupsWebApi = require(Groups.Networking.GroupsWebApi)

local options = {
	isLoading = false,
	loadFailure = false,
	groupsList = nil,
	canCreateGroup = true,
}

local function translateResultToGroup(options, p: string)
	local group = options.group or {}
	local role = options.role or {}
	local rank = if role.rank then role.rank else 0
	local owner = group.owner
	return {
		id = if group.id then group.id else 0,
		name = group.name,
		memberCount = group.memberCount,
		role = {
			name = role.name,
			rank = rank,
		},
		isPrimary = options.isPrimaryGroup or false,
		isOwner = if owner and owner.userId then tostring(owner.userId) == p else false,
		groupHasVerifiedBadge = group.hasVerifiedBadge or false,
		hasSocialModules = group.hasSocialModules or false,
		thumbnail = group.emblemUrl,
	}
end

local function compareNames(name: string, name2: string): boolean
	local lowerName = string.lower(name)
	local lowerName2 = string.lower(name2)

	local char = string.sub(lowerName, 1, 1)
	local char2 = string.sub(lowerName2, 1, 1)

	local flag = char >= "a" and char <= "z"
	local flag2 = char2 >= "a" and char2 <= "z"

	if not flag and flag2 then
		return true
	end
	if flag and not flag2 then
		return false
	end

	return lowerName < lowerName2
end

local function sortGroups(visibleGroups) -- 1 equivalent call inferred from this helper
	local clone = table.clone(visibleGroups)
	table.sort(clone, function(a, b)
		local isOwner = a.isOwner or false
		local bIsOwner = b.isOwner or false
		local name = a.name or ""
		local bName = b.name or ""

		if isOwner and bIsOwner then
			return compareNames(name, bName)
		end
		if isOwner then
			return true
		end
		if bIsOwner then
			return false
		end

		return compareNames(name, bName)
	end)
	return clone
end

local function getVisibleGroups(list, data)
	if not data or not data.groups then
		return {}
	end

	local dict = {}
	for _, item in ipairs(list) do
		dict[item.id] = item
	end

	local result = {}
	for _, group in ipairs(data.groups) do
		if group and group.canViewGroup and group.groupId then
			local groupId = tonumber(group.groupId)
			if groupId and dict[groupId] then
				table.insert(result, dict[groupId])
			end
		end
	end

	return result
end

local function movePrimaryGroupToFront(sortedGroups)
	local foundIndex

	for i, sortedGroup in ipairs(sortedGroups) do
		if sortedGroup.isPrimary then
			foundIndex = i
			break
		end
	end

	if not foundIndex then
		return sortedGroups
	end

	local sortedGroups2 = {}
	table.insert(sortedGroups2, sortedGroups[foundIndex])

	for i, sortedGroup in ipairs(sortedGroups) do
		if i ~= foundIndex then
			table.insert(sortedGroups2, sortedGroup)
		end
	end

	return sortedGroups2
end

local function deriveCanCreateGroup(data): boolean -- 2 equivalent calls inferred from this helper
	if not data then
		return true
	end
	local groupLimit = data.groupLimit
	local currentGroupCount = data.currentGroupCount
	if groupLimit and currentGroupCount then
		return groupLimit > currentGroupCount
	end
	return true
end

local function collectGroupIds(list)
	if not list then
		return {}
	end
	local result = {}
	for _, item in ipairs(list) do
		if item.group and item.group.id then
			table.insert(result, item.group.id)
		end
	end
	return result
end

local function createGroupsListStore()
	local signal, fn = Signals.createSignal(options)

	local effects = {}
	local list = {}

	local function cleanup()
		for _, effect in effects do
			effect()
		end
		for _, item in list do
			item()
		end
		effects = {}
		list = {}
	end

	local function fetchGroups(p: string)
		cleanup()

		fn({
			isLoading = true,
			loadFailure = false,
			groupsList = nil,
			canCreateGroup = true,
		})

		local userGroups, v = GroupsWebApi.GetUserGroupsWithRoles(p)
		local groupsMetadata, v2 = GroupsWebApi.GetGroupsMetadata()
		table.insert(list, v)
		table.insert(list, v2)

		local flag = false

		local effect = Signals.createEffect(function(p2)
			if flag then
				return
			end

			local result = userGroups(p2)
			if result.status == "Loading" then
				return
			end

			if result.status == "Failed" then
				flag = true
				fn({
					isLoading = false,
					loadFailure = true,
					groupsList = nil,
					canCreateGroup = true,
				})
				return
			end

			local data = if result.data and result.data.data then result.data.data else {}

			if #data == 0 then
				flag = true
				fn({
					isLoading = false,
					loadFailure = false,
					groupsList = {},
					canCreateGroup = true,
				})
				return
			end

			local groupIds = collectGroupIds(data)
			local groupPolicies, v = GroupsWebApi.GetGroupPolicies(groupIds)
			table.insert(list, v)

			local effect = Signals.createEffect(function(p3)
				if flag then
					return
				end

				local result = groupPolicies(p3)
				if result.status == "Loading" then
					return
				end

				local result2 = groupsMetadata(p3)
				local data2 = if result2.status == "Success" then result2.data else nil

				flag = true

				local data3 = if result.status == "Success" then result.data else nil

				local mapped = Cryo.List.map(data, function(options)
					return translateResultToGroup(options, p)
				end)

				local visibleGroups = if data3 then getVisibleGroups(mapped, data3) else {}
				local sortedGroups = sortGroups(visibleGroups) -- inferred equivalent call
				if #sortedGroups == 0 then
					fn({
						isLoading = false,
						loadFailure = false,
						groupsList = {},
						canCreateGroup = deriveCanCreateGroup(data2), -- inferred equivalent call
					})
					return
				end

				fn({
					isLoading = false,
					loadFailure = false,
					groupsList = movePrimaryGroupToFront(sortedGroups),

					canCreateGroup = deriveCanCreateGroup(data2), -- inferred equivalent call
				})
			end)

			table.insert(effects, effect)
		end)

		table.insert(effects, effect)
	end

	local function reset()
		cleanup()
		fn(options)
	end

	return {
		getState = signal,
		fetchGroups = fetchGroups,
		reset = reset,
	}
end

return createGroupsListStore