local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local Cryo = require(VirtualEvents.Parent.Cryo)
local React = require(VirtualEvents.Parent.React)

local udim = UDim.new(0, 12)

local function FacePile(props)
	local children = {}

	local result = React.useMemo(function()
		if props.desiredFirstUserId then
			local index = Cryo.List.find(props.userIds, props.desiredFirstUserId)

			if index then
				local clone = table.clone(props.userIds)
				table.remove(clone, index)
				table.insert(clone, 1, props.desiredFirstUserId)
				return clone
			end
		end

		return props.userIds
	end, { props.userIds, props.desiredFirstUserId })

	for layoutOrder, v in result do
		children[v] = React.createElement("ImageLabel", {
			LayoutOrder = layoutOrder,
			BackgroundColor3 = Color3.fromRGB(209, 209, 209),
			Image = ("rbxthumb://type=AvatarHeadShot&id=%s&w=100&h=100"):format(v),
			Size = UDim2.fromOffset(36, 36),
		}, {
			BorderRadius = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		})
	end

	return React.createElement("Frame", {
		LayoutOrder = props.layoutOrder,
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.XY,
	}, {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = udim,
		}),

		Faces = React.createElement(React.Fragment, nil, children),
	})
end

return FacePile