local Warn = warn
return setmetatable({
	mock = function(p)
		Warn = p
	end,
	unmock = function()
		Warn = warn
	end,
}, {
	__call = function(self, ...)
		Warn(...)
	end,
})