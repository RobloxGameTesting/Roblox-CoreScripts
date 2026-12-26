local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)

local ScrollbarOverlay = {}

function ScrollbarOverlay.connect(instance, state, p)
	local flag = false

	local function synchronize()
		if flag then
			return
		end
		local scrollBarThickness = instance.ScrollBarThickness
		state.Position = UDim2.fromOffset(
			if p == ViewRecycler.Axis.Y and instance.VerticalScrollBarPosition == Enum.VerticalScrollBarPosition.Left then scrollBarThickness else 0,
			0
		)
		if p == ViewRecycler.Axis.X then
			state.Size = UDim2.new(1, 0, 1, -scrollBarThickness)
		else
			state.Size = UDim2.new(1, -scrollBarThickness, 1, 0)
		end
	end

	synchronize()
	local scrollBarThicknessChangedConnection = instance:GetPropertyChangedSignal("ScrollBarThickness")
		:Connect(synchronize)
	local verticalScrollBarPositionChangedConnection = instance:GetPropertyChangedSignal("VerticalScrollBarPosition")
		:Connect(synchronize)

	return function()
		if flag then
			return
		end
		flag = true
		scrollBarThicknessChangedConnection:Disconnect()
		verticalScrollBarPositionChangedConnection:Disconnect()
	end
end

return ScrollbarOverlay