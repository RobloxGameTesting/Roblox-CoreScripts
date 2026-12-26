local function nameTyped(p)
	return p
end

local function validator(items)
	local set = {}
	for _, item in items do
		set[item] = true
	end
	return function(value: number?): number?
		return if type(value) == "number" and set[value] then value else nil
	end
end

return {
	nameTyped = nameTyped,
	validator = validator,
}