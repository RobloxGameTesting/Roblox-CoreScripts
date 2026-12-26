local Symbol = require(script.Symbol)

local Registryglobal = require(script["Registry.global"])

local Symbol2 = setmetatable({}, {
	__call = function(self, p: string?)
		return Symbol.new(p)
	end,
})

Symbol2.for_ = Registryglobal.getOrInit

return Symbol2