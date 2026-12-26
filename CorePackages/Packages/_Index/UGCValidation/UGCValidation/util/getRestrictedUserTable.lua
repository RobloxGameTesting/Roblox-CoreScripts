local success, result = pcall(function()
	return game:GetService("StudioService")
end)

local result2 = if success then result else nil
local parent = script.Parent.Parent

local Types = require(parent.util.Types)

local function getRestrictedUserTable()
	if result2 then
		return {
			{ creatorType = "User", id = result2:GetUserId() },
		}
	end
	return {}
end

return getRestrictedUserTable