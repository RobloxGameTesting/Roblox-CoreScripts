-- 1 of 1 functions is the same as in Symbol 1.0.0 (Roblox/luau-polyfill, MIT) and takes its names from there

return {
	new = function(name: string?)
		local self = newproxy(true)

		local wrappedName = "Symbol()"
		if name then
			wrappedName = ("Symbol(%s)"):format(name)
		end

		getmetatable(self).__tostring = function()
			return wrappedName
		end

		return self
	end,
}