local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local FFlagBuildFTUXChipFullBleed = require(BuildExperience.Flags.FFlagBuildFTUXChipFullBleed)

local Chip = Foundation.Chip
local ChipSize = Foundation.Enums.ChipSize
local Radius = Foundation.Enums.Radius
local ScrollView = Foundation.ScrollView
local Skeleton = Foundation.Skeleton
local View = Foundation.View
local Visibility = Foundation.Enums.Visibility

local function AnimatedChipSlot(props)
	return React.createElement(View, {
		LayoutOrder = props.index,
		tag = "auto-xy",
	}, {
		Skeleton = React.createElement(Skeleton, {
			LayoutOrder = props.index,
			Position = UDim2.fromOffset(0, 0),
			radius = Radius.Circle,
			Size = UDim2.fromOffset(props.tokens.Size.Size_2800, props.tokens.Size.Size_800),
			Visible = props.animationState.hasStarted:map(function(value)
				return not value
			end),
			testId = `PromptChipGroup.Skeleton{props.index}`,
		}),
		Chip = React.createElement(View, {
			GroupTransparency = props.animationState.groupTransparency,
			Visible = props.animationState.hasStarted,
			tag = "auto-xy",
			testId = `PromptChipGroup.Fade{props.index}`,
		}, {
			Content = React.createElement(Chip, {
				leading = props.chip.leading,
				onActivated = props.chip.onActivated,
				size = ChipSize.Medium,
				text = props.chip.text,
				testId = `PromptChipGroup.Chips--chip-{props.index}`,
			}),
		}),
	})
end

local function createEdgeFade(kind: string, xOffset: number)
	local isLeft = kind == "Left"

	return React.createElement(View, {
		AnchorPoint = Vector2.new(if isLeft then 0 else 1, 0),
		Position = UDim2.fromScale(if isLeft then 0 else 1, 0),
		Size = UDim2.new(0, xOffset, 1, 0),
		ZIndex = 2,
		tag = "bg-surface-0",
		testId = `PromptChipGroup.EdgeFade{kind}`,
	}, {
		Gradient = React.createElement("UIGradient", {
			Rotation = if isLeft then 180 else 0,
			Transparency = NumberSequence.new(1, 0),
		}),
	})
end

local function AnimatedChipGroupView(props)
	local children = {}
	for index, chip in props.chips do
		children[`Chip{index}`] = React.createElement(AnimatedChipSlot, {
			animationState = props.chipAnimationStates[index],
			chip = chip,
			index = index,
			tokens = props.tokens,
		})
	end
	for i = #props.chips + 1, #props.chips + props.skeletonCount do
		children[`Skeleton{i}`] = React.createElement(Skeleton, {
			LayoutOrder = i,
			radius = Radius.Circle,
			Size = UDim2.fromOffset(props.tokens.Size.Size_2800, props.tokens.Size.Size_800),
			testId = `PromptChipGroup.Skeleton{i}`,
		})
	end
	local edgeMargin = if FFlagBuildFTUXChipFullBleed then props.edgeMargin else nil
	if edgeMargin ~= nil then
		children.CanvasPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, edgeMargin),
			PaddingRight = UDim.new(0, edgeMargin),
		})
	end

	local scroll = React.createElement(ScrollView, {
		tag = "size-full-0 auto-y",
		testId = props.skeletonCount > 0 and "PromptChipGroup.Skeletons" or nil,
		layout = {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, props.tokens.Padding.Small),
		},
		scroll = {
			AutomaticSize = Enum.AutomaticSize.Y,
			AutomaticCanvasSize = Enum.AutomaticSize.X,
			CanvasSize = UDim2.fromScale(0, 1),
			ScrollingDirection = Enum.ScrollingDirection.X,
			scrollBarVisibility = Visibility.None,
		},
	}, children)

	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		ref = props.chipGroupRef,
		testId = "PromptChipGroup.Chips",
	}, {
		Scroll = if FFlagBuildFTUXChipFullBleed and edgeMargin ~= nil then nil else scroll,
		Bleed = if edgeMargin ~= nil
			then React.createElement(View, {
				Position = UDim2.fromOffset(-edgeMargin, 0),
				Size = UDim2.new(1, 2 * edgeMargin, 0, 0),
				tag = "auto-y",
				testId = "PromptChipGroup.Bleed",
			}, {
				Scroll = scroll,
				EdgeFadeLeft = createEdgeFade("Left", edgeMargin),
				EdgeFadeRight = createEdgeFade("Right", edgeMargin),
			})
			else nil,
	})
end

return AnimatedChipGroupView