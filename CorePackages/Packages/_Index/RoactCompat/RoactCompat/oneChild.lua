-- 2 of 2 functions are the same as in Roact in RoactCompat 17.3.14 (Roblox/roact, Apache-2.0) and take their names from there

local Packages = script.Parent.Parent
local React = require(Packages.React)
local ReactGlobals = require(Packages.ReactGlobals)

local warnOnce = require(script.Parent.warnOnce)

local function oneChild(children)
	if ReactGlobals.__DEV__ and ReactGlobals.__COMPAT_WARNINGS__ then
		warnOnce(
			"oneChild",
			"You likely don't need this at all! If you were assigning children via `React.oneChild(someChildren)`, you can simply use `someChildren` directly."
		)
	end

	if not children then
		return nil
	end

	local key, child = next(children)

	if not child then
		return nil
	end

	local after = next(children, key)

	if after then
		error("Expected at most one child, had more than one child.", 2)
	end

	return React.Children.only(child)
end

return oneChild