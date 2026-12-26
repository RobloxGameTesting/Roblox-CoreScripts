local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local Enums = require(UserList.Common.Enums)

return function()
	local formFactor = useSelector(function(p)
		return p.FormFactor
	end)

	return { formFactor = formFactor }
end