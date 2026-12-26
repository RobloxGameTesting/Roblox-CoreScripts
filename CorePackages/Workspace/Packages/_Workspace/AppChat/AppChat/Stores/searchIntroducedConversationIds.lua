local set = {}

local function add(key: string)
	set[key] = true
end

local function remove(key: string)
	set[key] = nil
end

local function has(key: string): boolean
	return set[key] == true
end

local function clear()
	set = {}
end

return {
	add = add,
	remove = remove,
	has = has,
	clear = clear,
}