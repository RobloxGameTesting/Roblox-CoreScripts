-- 2 of 2 functions are the same as in RoactCompat 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)
local warnOnce = require(script.Parent.warnOnce)

return function(_config)
	if ReactGlobals.__DEV__ and ReactGlobals.__COMPAT_WARNINGS__ then
		warnOnce(
			"setGlobalConfig",
			"Roact 17 uses a `ReactGlobals.__DEV__` flag to enable development behavior. If you're seeing this warning, you already have it enabled. Please remove any redundant uses of `setGlobalConfig`."
		)
	end
end