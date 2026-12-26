local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)

local function Box(props)
	local clone = if props.children then table.clone(props.children) else {}
	local clone2 = table.clone(props)
	clone2.cornerRadius = nil
	clone2.padding = nil
	clone2.children = nil
	local props2

	if typeof(props.padding) == "number" then
		props2 = {
			PaddingBottom = UDim.new(0, props.padding),
			PaddingLeft = UDim.new(0, props.padding),
			PaddingRight = UDim.new(0, props.padding),
			PaddingTop = UDim.new(0, props.padding),
		}
	elseif typeof(props.padding) == "table" then
		props2 = {
			PaddingTop = UDim.new(0, if props.padding and props.padding[1] then props.padding[1] else 0),
			PaddingRight = UDim.new(0, if props.padding and props.padding[2] then props.padding[2] else 0),
			PaddingBottom = UDim.new(0, if props.padding and props.padding[3] then props.padding[3] else 0),
			PaddingLeft = UDim.new(0, if props.padding and props.padding[4] then props.padding[4] else 0),
		}
	else
		props2 = nil
	end
	if props2 then
		clone.Padding = React.createElement("UIPadding", props2)
	end
	if props.cornerRadius then
		clone.Radius = React.createElement("UICorner", { CornerRadius = props.cornerRadius })
	end

	return React.createElement("Frame", clone2, clone)
end

return Box