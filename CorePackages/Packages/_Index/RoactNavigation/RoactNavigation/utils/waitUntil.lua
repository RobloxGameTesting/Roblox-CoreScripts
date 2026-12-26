-- 2 of 2 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local root = script.Parent.Parent
local Packages = root.Parent

local ReactRoblox = require(Packages.Dev.ReactRoblox)

return function(predicate, timeout)
	timeout = timeout or 1
	local waitedTime = 0
	while timeout > waitedTime and not predicate() do
		ReactRoblox.act(function()
			waitedTime += task.wait()
		end)
	end
end