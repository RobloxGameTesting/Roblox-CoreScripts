local function strict(p, p2: string?)
	local v = p2 or tostring(p)

	return setmetatable(p, {
		__index = function(self, key)
			local message = ("%q (%s) is not a valid member of %s"):format(tostring(key), typeof(key), v)

			error(message, 2)
		end,

		__newindex = function(self, key)
			local message = ("%q (%s) is not a valid member of %s"):format(tostring(key), typeof(key), v)

			error(message, 2)
		end,
	})
end

return strict