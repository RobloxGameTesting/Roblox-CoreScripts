local function createAppVisibilityTracker(p)
	local flag = false
	p.OnHide:Connect(function()
		flag = true
	end)
	p.OnUnhide:Connect(function()
		flag = false
	end)
	return function()
		return flag
	end
end

return createAppVisibilityTracker