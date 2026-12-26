local function getKey(p) -- 1 equivalent call inferred from this helper
	return p.stable_key
end

local function valuesEqual(items, option, options): boolean
	if items == option then
		return true
	end
	if type(items) ~= "table" or type(option) ~= "table" then
		return false
	end
	local options2 = options or {}
	if options2[items] == option then
		return true
	end
	options2[items] = option
	for k, item in items do
		if not valuesEqual(item, option[k], options2) then
			return false
		end
	end
	for k in option do
		if items[k] == nil then
			return false
		end
	end
	return true
end

local function itemContentsEqual(a, b): boolean
	for k, items in a do
		if k ~= "position" and not valuesEqual(items, b[k]) then
			return false
		end
	end
	for k in b do
		if k ~= "position" and a[k] == nil then
			return false
		end
	end
	return true
end

local function build(list, p)
	local items = if p ~= nil then p.items else {}
	local byKey = if p ~= nil then p.byKey else {}
	local items2 = table.create(#list)
	local byKey2 = {}
	local v = false
	for i = #list, 1, -1 do
		local lastValue = list[i]
		local key = getKey(lastValue) -- inferred equivalent call
		if byKey2[key] == nil then
			local entry = byKey[key]
			if entry ~= nil and (entry == lastValue or itemContentsEqual(entry, lastValue)) then
				lastValue = entry
			end
			table.insert(items2, lastValue)
			byKey2[key] = lastValue
			v = v or items[#items2] ~= lastValue
		end
	end
	if p ~= nil and not v and #items2 == #items then
		return p
	end
	return {
		items = items2,
		byKey = byKey2,
	}
end

return {
	build = build,
	getKey = getKey,
}