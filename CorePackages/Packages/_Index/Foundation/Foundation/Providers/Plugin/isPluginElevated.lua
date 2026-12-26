local function isPluginElevated(object)
	local success = pcall(function()
		return object:GetPluginComponent("Panels")
	end)

	return success
end

return isPluginElevated