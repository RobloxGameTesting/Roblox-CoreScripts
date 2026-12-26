local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)

local transparentFrame = require(ViewRecyclerRoblox.RobloxAdapter.transparentFrame)

local Axis = ViewRecycler.Axis

local EndLimitFrame = {}

function EndLimitFrame.new()
	local ViewRecyclerEndLimit = transparentFrame("ViewRecyclerEndLimit")
	local Spacer = transparentFrame("Spacer")
	Spacer.Parent = ViewRecyclerEndLimit

	return {
		instance = ViewRecyclerEndLimit,
		place = function(parent, p, p2, p3: number, zIndex)
			local clamped = math.max(0, p3 - p2)
			if p == Axis.X then
				ViewRecyclerEndLimit.AnchorPoint = Vector2.xAxis
				ViewRecyclerEndLimit.Position = UDim2.fromOffset(p3, 0)
				ViewRecyclerEndLimit.Size = UDim2.fromScale(0, 1)
				ViewRecyclerEndLimit.AutomaticSize = Enum.AutomaticSize.X
				Spacer.Size = UDim2.fromOffset(clamped, 0)
			else
				ViewRecyclerEndLimit.AnchorPoint = Vector2.yAxis
				ViewRecyclerEndLimit.Position = UDim2.fromOffset(0, p3)
				ViewRecyclerEndLimit.Size = UDim2.fromScale(1, 0)
				ViewRecyclerEndLimit.AutomaticSize = Enum.AutomaticSize.Y
				Spacer.Size = UDim2.fromOffset(0, clamped)
			end
			ViewRecyclerEndLimit.ZIndex = zIndex
			ViewRecyclerEndLimit.Parent = parent
		end,
		destroy = function()
			ViewRecyclerEndLimit:Destroy()
		end,
	}
end

return EndLimitFrame