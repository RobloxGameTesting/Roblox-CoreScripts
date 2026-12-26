local function getConnectedWires(object, p: string)
	local success, result = pcall(function()
		return object:GetConnectedWires(p)
	end)

	return if success then result else {}
end

return getConnectedWires