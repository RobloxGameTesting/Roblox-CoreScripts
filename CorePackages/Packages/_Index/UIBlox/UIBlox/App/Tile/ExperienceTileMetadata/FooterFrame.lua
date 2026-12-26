local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local React = require(parent5.React)
local Cryo = require(parent5.Cryo)

local v = { size = UDim2.fromScale(1, 1) }

local function FooterFrame(p)
	local joined = Cryo.Dictionary.join(v, p)

	return React.createElement("Frame", {
		Size = joined.size,
		Position = joined.position,
		AnchorPoint = joined.anchorPoint,
		LayoutOrder = joined.layoutOrder,
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
	}, joined.children)
end

return FooterFrame