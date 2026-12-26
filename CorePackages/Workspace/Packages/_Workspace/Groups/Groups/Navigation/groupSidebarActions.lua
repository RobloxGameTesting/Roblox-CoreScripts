local v = {}

local dict = {}

local v2 = {}

local function add(dict, key: string, p) -- 3 equivalent calls inferred from this helper
	local list = dict[key]
	if not list then
		list = {}
		dict[key] = list
	end
	table.insert(list, p)
	return function()
		local index = table.find(list, p)
		if index then
			table.remove(list, index)
		end
		if #list == 0 and dict[key] == list then
			dict[key] = nil
		end
	end
end

local function latest(dict, key: string?) -- 3 equivalent calls inferred from this helper
	local v = if key then dict[key] else nil
	return if v then v[#v] else nil
end

local function linkedHandler(key: string?) -- 1 equivalent call inferred from this helper
	local v3 = if key then dict[key] else nil
	if not v3 then
		return nil
	end
	for i = #v3, 1, -1 do
		local latest2 = latest(v, v3[i]) -- inferred equivalent call
		if latest2 then
			return latest2
		end
	end
	return nil
end

local GroupSidebarActions = {}

function GroupSidebarActions.register(p: string, callback)
	return add(v, p, callback) -- inferred equivalent call
end

function GroupSidebarActions.link(a: string, b: string)
	return add(dict, a, b) -- inferred equivalent call
end
function GroupSidebarActions.openGroup(p: string?, p2: string?, p3: string?, p4: string?, p5: string?)
	local fn = latest(v, p) or linkedHandler(p) -- inferred equivalent call
	if fn then
		fn(p2, p3, p4, p5)
	end
end
function GroupSidebarActions.registerExplore(p: string, callback)
	return add(v2, p, callback) -- inferred equivalent call
end
function GroupSidebarActions.exploreClicked(p: string?)
	local fn = latest(v2, p) -- inferred equivalent call
	if fn then
		fn()
	end
end

return GroupSidebarActions