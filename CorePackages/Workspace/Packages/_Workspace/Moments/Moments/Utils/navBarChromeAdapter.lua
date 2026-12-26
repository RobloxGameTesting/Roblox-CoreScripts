local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local AppNavBar = require(parent.AppNavBar)

local function createNavBarChromeAdapter(options)
	local options2 = options or {}

	local visibilityControl = options2.visibilityControl or AppNavBar.VisibilityControl
	local isEnabled = (options2.isScrollAwayEnabled or AppNavBar.getScrollAwayEnabled)()

	local function setVisible(visible: boolean)
		if not isEnabled then
			return
		end
		if visible then
			visibilityControl.show()
		else
			visibilityControl.hide()
		end
	end

	local function dispose()
		if not isEnabled then
			return
		end
		visibilityControl.show()
	end

	local function followDrag(p: number)
		local onTouchMoved = visibilityControl.onTouchMoved
		if isEnabled and onTouchMoved ~= nil then
			onTouchMoved(p)
		end
	end

	return {
		isEnabled = isEnabled,
		setVisible = setVisible,
		dispose = dispose,
		followDrag = followDrag,
	}
end

return createNavBarChromeAdapter