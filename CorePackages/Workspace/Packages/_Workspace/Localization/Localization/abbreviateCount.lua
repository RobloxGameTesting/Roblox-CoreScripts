local NumberLocalization = require(script.Parent.NumberLocalization)

return function(a, b)
	return NumberLocalization.abbreviate(a, b)
end