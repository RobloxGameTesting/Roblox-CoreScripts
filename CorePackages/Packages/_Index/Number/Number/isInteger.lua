return function(value): boolean
	return type(value) == "number" and value ~= math.huge and value == math.floor(value)
end