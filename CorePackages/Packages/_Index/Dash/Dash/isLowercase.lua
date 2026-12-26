-- 2 of 2 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local assertEqual = require(Dash.assertEqual)

local function isLowercase(input: string): boolean
	assertEqual(#input > 0, true, "Attempted to call Dash.isLowercase with an empty string")
	local firstLetter = input:sub(1, 1)
	return firstLetter == firstLetter:lower()
end
return isLowercase