local None = newproxy(true)
local metatable = getmetatable(None)
function metatable.__tostring(): string
	return "Object.None"
end

return None