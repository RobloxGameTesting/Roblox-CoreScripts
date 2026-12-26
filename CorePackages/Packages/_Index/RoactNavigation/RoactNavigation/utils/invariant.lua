-- 3 of 3 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local function validateFormat(_: string?) end

if _G.__DEV__ then
	validateFormat = function(format: string?)
		if format == nil then
			error("invariant requires an error message argument")
		end
	end
end

local function invariant(condition: boolean, format: string?, ...)
	validateFormat(format)

	if not condition then
		if format == nil then
			error(
				"Minified exception occurred; use the non-minified dev environment for the full error message and additional helpful warnings.",
				2
			)
		else
			error(string.format(format, ...), 2)
		end
	end
end

return invariant