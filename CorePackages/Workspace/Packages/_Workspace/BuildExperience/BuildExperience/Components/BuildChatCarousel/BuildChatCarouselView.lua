local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local BuildChatCarouselTypes = require(script.Parent.BuildChatCarouselTypes)

local View = Foundation.View

local function BuildChatCarouselView(props)
	local testId = props.testId or "BuildChatCarousel"
	local cardSize = props.cardSize

	local children = {}
	for layoutOrder, card in props.cards do
		children[`Card{layoutOrder}`] = React.createElement(View, {
			LayoutOrder = layoutOrder,
			Size = UDim2.fromOffset(cardSize.X, cardSize.Y),
			tag = "radius-large clip",
			testId = `{testId}.Card{layoutOrder}`,
		}, {
			Content = card.render({
				isSelected = layoutOrder == props.selectedIndex,
				distanceFromSelected = math.abs(layoutOrder - props.selectedIndex),
			}),
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-medium size-full padding-y-medium",
		testId = testId,
	}, {
		Viewport = React.createElement(View, {
			LayoutOrder = 1,
			tag = "fill size-full-0",
			onAbsoluteSizeChanged = props.onViewportSizeChanged,
			testId = `{testId}.Viewport`,
		}, {
			DragSurface = React.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				[React.Event.InputBegan] = props.onDragInputBegan,
			}, {
				Strip = React.createElement(View, {
					tag = "row gap-medium size-full",
					Position = props.stripOffset:map(function(xOffset: number)
						return UDim2.fromOffset(xOffset, 0)
					end),
				}, children),
			}),
		}),
	})
end

return BuildChatCarouselView