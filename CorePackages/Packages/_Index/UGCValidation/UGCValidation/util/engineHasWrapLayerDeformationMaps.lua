return function()
	local wrapLayer = Instance.new("WrapLayer")
	local success = pcall(function()
		return wrapLayer.RotateScaleDeformationMap
	end)
	wrapLayer:Destroy()
	return success
end