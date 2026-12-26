-- 2 of 2 functions are the same as in RoactCompat 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)
local React = require(Packages.React)

local warnOnce = require(script.Parent.warnOnce)

return function(elements)
	if ReactGlobals.__DEV__ and ReactGlobals.__COMPAT_WARNINGS__ then
		warnOnce(
			"createFragment",
			"Please instead use:\n\tReact.createElement(React.Fragment, ...)"
		)
	end
	return React.createElement(React.Fragment, nil, elements)
end