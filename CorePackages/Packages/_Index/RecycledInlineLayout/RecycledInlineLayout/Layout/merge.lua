local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")

local Reactive = require(RecycledInlineLayout.Utils.Reactive)
local Types = require(RecycledInlineLayout.Types)

local object = setmetatable({}, { __mode = "k" })
local function styleNames(definition)
	local list = object[definition]
	if list == nil then
		list = {}
		for k, v in definition.props do
			if v.layout == "none" and v.delivery == "binding" then
				table.insert(list, k)
			end
		end
		table.sort(list)
		object[definition] = list
	end
	return list
end

local function runKind(item)
	local lastKind
	for _, key in styleNames(item.leaf.definition) do
		local kind = Reactive.kindOf(item.props[key])
		if kind ~= nil then
			if lastKind ~= nil and lastKind ~= kind then
				return false
			end
			lastKind = kind
		end
	end
	return lastKind
end

local function canJoin(item, item2, merge, labelKey, p)
	if
		item2.leaf.definition ~= item.leaf.definition
		or item2.props.testId ~= nil
		or not merge.canMerge(item2.props)
	then
		return false, p
	end
	if merge.labelKey(item2.props) ~= labelKey then
		return false, p
	end
	local result = runKind(item2)
	if result == false then
		return false, p
	end
	if p ~= nil and result ~= nil and result ~= p then
		return false, p
	end
	return true, if p ~= nil then p else result
end

local function allShare(members, sharedOnly): boolean
	local props = members[1].leaf.definition.props
	for _, item in sharedOnly do
		local entry = members[1].props[item]
		for i = 2, #members do
			local entry2 = members[i].props[item]
			if Reactive.kindOf(entry) ~= nil or Reactive.kindOf(entry2) ~= nil then
				if not rawequal(entry, entry2) then
					return false
				end
			elseif not props[item].equals(entry, entry2) then
				return false
			end
		end
	end
	return true
end

local function snapshot(props, items) -- 1 equivalent call inferred from this helper
	local clone = table.clone(props)
	for _, item in items do
		clone[item] = Reactive.peek(clone[item])
	end
	return clone
end

local function combine(members, merge, p, p2)
	local member = members[1]
	local list = styleNames(member.leaf.definition)
	local list2 = table.create(#members)
	local membersWidth, maxY = 0, 0
	for k, member2 in members do
		list2[k] = snapshot(member2.props, list) -- inferred equivalent call
		membersWidth += member2.size.X
		maxY = math.max(maxY, member2.size.Y)
	end
	local base = merge.base(list2)

	local sharedOnly = merge.sharedOnly
	local set = {}
	if sharedOnly ~= nil then
		local allShare2 = allShare(members, sharedOnly)
		for _, key in sharedOnly do
			if allShare2 then
				set[key] = true
			else
				base[key] = nil
			end
		end
	end
	local clone = table.clone(base)

	local dict = {}
	local dict2 = {}
	for _, item in list do
		local entry = member.props[item]
		local flag = true
		for i = 2, #members do
			if not rawequal(members[i].props[item], entry) then
				flag = false
				break
			end
		end
		if set[item] then
			flag = true
		elseif sharedOnly ~= nil and table.find(sharedOnly, item) ~= nil then
			flag = false
		end
		if flag and (Reactive.kindOf(entry) == nil or merge.label.props[item] ~= nil) then
			if Reactive.kindOf(entry) ~= nil then
				clone[item] = entry
			end
		else
			for k, member2 in members do
				local entry2 = member2.props[item]
				if Reactive.kindOf(entry2) ~= nil then
					dict[k] = dict[k] or {}
					dict[k][item] = true
					dict2[`{k}.{item}`] = entry2
				end
			end
		end
	end

	local function build(dict3): string -- 1 equivalent call inferred from this helper
		local markups = table.create(#members)
		for k, item in list2 do
			local v = item
			if dict3 ~= nil and dict[k] ~= nil then
				v = table.clone(item)
				for k2 in dict[k] do
					v[k2] = dict3[`{k}.{k2}`]
				end
			end
			markups[k] = merge.markup(v, base)
		end
		return table.concat(markups)
	end

	local clone2 = table.clone(base)
	clone2.Markup = build(nil) -- inferred equivalent call

	local measured = merge.label.measure(clone2, p)
	clone.Markup = if next(dict2) ~= nil then Reactive.combine(p2, dict2, build) else clone2.Markup
	return {
		leaf = {
			type = "Leaf",
			key = `{member.leaf.key}~merged`,
			definition = merge.label,
			props = clone,
			spans = {},
		},
		props = clone,
		size = Vector2.new(math.max(membersWidth, measured.X), maxY),
		index = member.index,
		members = members,
		membersWidth = membersWidth,
	}
end

local function mergeRow(list, p)
	local result = {}
	local v = 1
	while v <= #list do
		local item = list[v]
		local merge = item.leaf.definition.merge
		local v2 = v
		local v3
		local v4 = merge ~= nil and runKind(item)

		if merge ~= nil and v4 ~= false and item.props.testId == nil and merge.canMerge(item.props) then
			v3 = v4
			local labelKey = merge.labelKey(item.props)
			while v2 < #list do
				local success, result2 = canJoin(item, list[v2 + 1], merge, labelKey, v3)
				if not success then
					break
				end
				v3 = result2
				v2 += 1
			end
		end
		if v2 > v then
			table.insert(result, combine(table.move(list, v, v2, 1, {}), merge, p, v3))
		else
			table.insert(result, item)
		end
		v = v2 + 1
	end
	return result
end

return mergeRow