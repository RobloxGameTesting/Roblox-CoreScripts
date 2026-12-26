local UiShellEvents = script:FindFirstAncestor("UiShellEvents")
local parent = UiShellEvents.Parent
local t = require(parent.t)
local Logger = require(UiShellEvents.Logger)

local strictInterface = t.strictInterface({ page = t.string })

return function(object, p: string, p2)
	local success, result = strictInterface(p2)
	if not success then
		Logger:error(result)
	end

	object:sendEventDeferred(p, "uiShellStatusBarTapped", p2)
end