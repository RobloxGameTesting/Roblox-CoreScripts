local Foundation = script:FindFirstAncestor("Foundation")
local Wrappers = require(Foundation.Utility.Wrappers)

local function isPluginSecurity()
	local coreGui = Wrappers.Services.CoreGui
	local success = pcall(function()
		local _children = coreGui:GetChildren()
	end)

	return success
end

return isPluginSecurity