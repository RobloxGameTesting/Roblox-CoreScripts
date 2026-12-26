-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local Dash = script.Parent

local function assertEqual(left, right, formattedErrorMessage: string?)
	if left ~= right then
		local Error = require(Dash.Error)

		local TypeError = Error.new(
			"AssertError",
			formattedErrorMessage or `Left "{left}" does not equal right "{right}"`
		)
		TypeError:throw({
			left = left,
			right = right,
		})
	end
end

return assertEqual