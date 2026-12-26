local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)

local Axis = ViewRecycler.Axis
local axisMap = require(ViewRecyclerRoblox.RobloxAdapter.axisMap)

local SlotGeometry = {}

function SlotGeometry.get(p, p2, flag: boolean, p3: number?)
	if p == nil then
		if not flag then
			return UDim2.new(), UDim2.new()
		end
		return UDim2.new(), SlotGeometry.getHostSize(SlotGeometry.getAutomaticSize(p2, true))
	end
	return axisMap.positionFor(p, p2, p3), axisMap.sizeFor(p, p2, flag)
end

function SlotGeometry.getAutomaticSize(p, flag: boolean)
	if not flag then
		return Enum.AutomaticSize.None
	end
	return if p == Axis.Y then Enum.AutomaticSize.Y else Enum.AutomaticSize.X
end

function SlotGeometry.getHostSize(automaticSize): UDim2
	if automaticSize == Enum.AutomaticSize.None then
		return UDim2.fromScale(1, 1)
	elseif automaticSize == Enum.AutomaticSize.X then
		return UDim2.fromScale(0, 1)
	elseif automaticSize == Enum.AutomaticSize.Y then
		return UDim2.fromScale(1, 0)
	end
	return UDim2.new()
end

return SlotGeometry