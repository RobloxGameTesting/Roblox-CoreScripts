local function isWirable(object)
	local success = pcall(function()
		object:GetInputPins()
		object:GetOutputPins()
		object:GetConnectedWires("Foo")
	end)

	return success
end

return isWirable