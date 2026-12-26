local parent = script.Parent.Parent

local Types = require(parent.Types)

local v

local function set(value)
	v = value
end

local function consume()
	local v2 = v
	v = nil
	return v2
end

return {
	set = set,
	consume = consume,
}