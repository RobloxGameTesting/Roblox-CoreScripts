local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local Cryo = require(VirtualEvents.Parent.Cryo)
local React = require(VirtualEvents.Parent.React)
local Foundation = require(VirtualEvents.Parent.Foundation)

local Image = Foundation.Image

local useTokens = Foundation.Hooks.useTokens

local udim = UDim.new(0, -8)

local function EventSocialProof(props)
	local tokens = useTokens()

	local result = React.useMemo(function()
		if props.desiredFirstUserId and Cryo.List.find(props.userIds, props.desiredFirstUserId) then
			return props.desiredFirstUserId
		end

		return props.userIds[1]
	end, { props.userIds, props.desiredFirstUserId })

	local userId = React.useMemo(function()
		return props.userIds[2] or nil
	end, { props.userIds })

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.XY,
	}, {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = udim,
		}),

		FirstUser = if result
			then React.createElement("Frame", {
				BackgroundColor3 = tokens.Inverse.Surface.Surface_300.Color3,
				Size = UDim2.fromOffset(25, 25),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				ZIndex = 3,
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				FirstUserFace = React.createElement(Image, {
					ZIndex = 4,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					tag = "radius-circle",
					Image = ("rbxthumb://type=AvatarHeadShot&id=%s&w=100&h=100"):format(result),
					backgroundStyle = {
						Color3 = tokens.Color.Shift.Shift_200.Color3,
						Transparency = 0,
					},
					Size = UDim2.fromOffset(20, 20),
				}),
			})
			else nil,

		SecondUser = if userId
			then React.createElement("Frame", {
				BackgroundColor3 = tokens.Inverse.Surface.Surface_300.Color3,
				Size = UDim2.fromOffset(25, 25),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				ZIndex = 1,
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				SecondUserFace = React.createElement(Image, {
					ZIndex = 2,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					tag = "radius-circle",
					Image = ("rbxthumb://type=AvatarHeadShot&id=%s&w=100&h=100"):format(userId),
					backgroundStyle = {
						Color3 = tokens.Color.Shift.Shift_200.Color3,
						Transparency = 0,
					},
					Size = UDim2.fromOffset(20, 20),
				}),
			})
			else nil,
	})
end

return EventSocialProof