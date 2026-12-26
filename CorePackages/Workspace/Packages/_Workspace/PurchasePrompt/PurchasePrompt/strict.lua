local function invalidKey(p, value)
	local message = ("%q (%s) is not a valid member of %s"):format(tostring(value), typeof(value), tostring(p))

	error(message, 2)
end

local function strict(p, p2)
	return setmetatable(p, {
		__index = invalidKey,
		__newindex = invalidKey,
		__tostring = function()
			return p2
		end,
	})
end

return strict