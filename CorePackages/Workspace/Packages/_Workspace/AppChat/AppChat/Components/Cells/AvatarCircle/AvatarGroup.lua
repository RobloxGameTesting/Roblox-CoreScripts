local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)

local Frame = require(AppChat.Components.Common.Frame)
local UIListLayout = require(AppChat.Components.Common.UIListLayout)
local AvatarThumbnail = require(script.Parent.AvatarThumbnail)
local CircleMask = require(script.Parent.CircleMask)

local function AvatarGroup(props)
	local len = #props.thumbnails
	local halfLen = len / 2
	local halfLen2 = len % 2 == 0 and halfLen or math.floor(halfLen)
	local difference = len - halfLen2

	local v = {}
	local v2 = {}

	for layoutOrder, thumbnail in props.thumbnails do
		local udim
		local xScale = 0
		local v3, borderObject

		if layoutOrder <= halfLen2 then
			udim = UDim2.new(1 / halfLen2, 0, 1 / halfLen2, 0)
			v3 = v

			if len == 3 or len == 2 then
				xScale = 0.125
			end

			borderObject = React.createElement(Frame, {
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
			}, {
				border = React.createElement(Frame, {
					Size = UDim2.new(1, 0, 0, 2),
					Position = UDim2.new(0, 0, 1, -1),
					BackgroundColor3 = props.circleDividerColor3,
					BackgroundTransparency = props.circleDividerTransparency,
				}),

				borderVertical = React.createElement(Frame, {
					Size = UDim2.new(0, 2, 1, 0),
					Position = UDim2.new(0, -1, 0, 0),
					BackgroundColor3 = props.circleDividerColor3,
					BackgroundTransparency = props.circleDividerTransparency,
				}),
			})
		else
			udim = UDim2.new(1 / difference, 0, 1 / difference, 0)
			v3 = v2

			if len == 2 then
				xScale = -0.125
			end

			borderObject = React.createElement(
				Frame,
				{ ZIndex = 2 },
				{
					border = React.createElement(Frame, {
						Size = UDim2.new(1, 0, 0, 2),
						Position = UDim2.new(0, 0, 0, -1),
						BackgroundColor3 = props.circleDividerColor3,
						BackgroundTransparency = props.circleDividerTransparency,
					}),

					borderVertical = React.createElement(Frame, {
						Size = UDim2.new(0, 2, 1, 0),
						Position = UDim2.new(0, -1, 0, 0),
						BackgroundColor3 = props.circleDividerColor3,
						BackgroundTransparency = props.circleDividerTransparency,
					}),
				}
			)
		end

		v3["thumbnail-" .. tostring(layoutOrder)] = React.createElement(Frame, {
			Size = udim,
			ClipsDescendants = true,
			LayoutOrder = layoutOrder,
		}, {
			headshotContainer = React.createElement(Frame, {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.new(xScale, 0, 0, 0),
			}, {
				headshot = React.createElement(AvatarThumbnail, { thumbnail = thumbnail }),
			}),

			borderObject = borderObject,
		})
	end

	local fragment = React.createElement(React.Fragment, {}, {
		uiCorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		left = React.createElement(Frame, {
			Size = UDim2.new(1, -1, 1, 0),
			Position = UDim2.fromScale(-0.5, 0),
		}, {
			elementContainer = React.createElement(Frame, { Size = UDim2.fromScale(1, 1) }, {
				layout = React.createElement(UIListLayout, {
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
				}),
			}, v),
		}),

		right = React.createElement(Frame, {
			Size = UDim2.new(1, -1, 1, 0),
			Position = UDim2.new(0.5, -2, 0, 0),
		}, {
			elementContainer = React.createElement(Frame, { Size = UDim2.fromScale(1, 1) }, {
				layout = React.createElement(UIListLayout, {
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
				}),
			}, v2),
		}),
	})

	return React.createElement(CircleMask, {
		circleColor3 = props.circleColor3,
		circleTransparency = props.circleTransparency,
		circleInteriorBackgroundColor3 = props.circleInteriorBackgroundColor3,
		circleInteriorBackgroundTransparency = props.circleInteriorBackgroundTransparency,
		circleDividerColor3 = props.circleDividerColor3,
		circleDividerTransparency = props.circleDividerTransparency,
		LayoutOrder = props.LayoutOrder,
		overlaySize = props.overlaySize,
		onActivated = props.onActivated,
		selectable = props.selectable,
	}, { fragment = fragment })
end

return AvatarGroup