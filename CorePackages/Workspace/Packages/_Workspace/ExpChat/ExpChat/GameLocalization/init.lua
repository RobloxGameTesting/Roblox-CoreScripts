local functions = {
	TranslateGameText = function(_, _, p)
		return p
	end,
}

local GameLocalization = require(script.GameLocalization)
return GameLocalization(functions)