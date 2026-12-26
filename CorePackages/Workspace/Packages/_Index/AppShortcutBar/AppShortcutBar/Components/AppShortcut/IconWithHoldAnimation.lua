local AppShortcutBar = script:FindFirstAncestor("AppShortcutBar")
local parent = AppShortcutBar.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Motion = require(parent.Motion)
local isBuilderIcon = Foundation.Utility.isBuilderIcon

local useTokens = Foundation.Hooks.useTokens
local Icon = Foundation.Icon

local function useAnimationValues(progress)
	local result = React.useMemo(function()
		return {
			initial = Motion.createState(
				{ scale = 1, ringScale = 1 },
				{
					default = Motion.transition({ duration = 0.2 }),
				}
			),
			target = Motion.createState(
				{ scale = 0.8, ringScale = 1.15 },
				{
					default = Motion.transition({ duration = 0.3 }),
				}
			),
		}
	end, {})

	local motion, fn = Motion.useMotion(result.initial)
	React.useEffect(function()
		fn(if progress then result.target else result.initial)
	end, { progress, fn, result })

	return motion
end

local function CircularProgress(props)
	local tokens = useTokens()
	local size = props.size
	local progress = props.progress

	local numberSequence = React.useMemo(function()
		return NumberSequence.new({
			NumberSequenceKeypoint.new(0, tokens.Color.Content.Emphasis.Transparency),
			NumberSequenceKeypoint.new(0.4999, tokens.Color.Content.Emphasis.Transparency),
			NumberSequenceKeypoint.new(0.5, 0.5),
			NumberSequenceKeypoint.new(1, 0.5),
		})
	end, { tokens })

	local colorSequence = React.useMemo(function()
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, tokens.Color.Content.Emphasis.Color3),
			ColorSequenceKeypoint.new(0.4999, tokens.Color.Content.Emphasis.Color3),
			ColorSequenceKeypoint.new(0.5, tokens.Color.Content.Muted.Color3),
			ColorSequenceKeypoint.new(1, tokens.Color.Content.Muted.Color3),
		})
	end, { tokens })

	local rotation = React.useMemo(function()
		if progress then
			return (progress:map(function(value: number)
				return math.clamp(value * 360, 180, 360)
			end))
		end
		return 180
	end, { progress })

	local rotation2 = React.useMemo(function()
		if progress then
			return (progress:map(function(value: number)
				return math.clamp(value * 360, 0, 180)
			end))
		end
		return 0
	end, { progress })

	return React.createElement("Frame", {
		Size = size,
		BackgroundTransparency = 1,
	}, {
		Left = React.createElement("Frame", {
			Size = UDim2.fromScale(0.5, 1),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
		}, {
			Image = React.createElement("ImageLabel", {
				Image = "rbxasset://textures/ui/Controls/RadialFill@3x.png",
				Size = UDim2.fromScale(2, 1),
				BackgroundTransparency = 1,
			}, {
				Gradient = React.createElement("UIGradient", {
					Transparency = numberSequence,
					Color = colorSequence,
					Rotation = rotation,
				}),
			}),
		}),
		Right = React.createElement("Frame", {
			Size = UDim2.fromScale(0.5, 1),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Position = UDim2.fromScale(0.5, 0),
		}, {
			Image = React.createElement("ImageLabel", {
				Image = "rbxasset://textures/ui/Controls/RadialFill@3x.png",
				Size = UDim2.fromScale(2, 1),
				Position = UDim2.fromScale(-1, 0),
				BackgroundTransparency = 1,
			}, {
				Gradient = React.createElement("UIGradient", {
					Transparency = numberSequence,
					Color = colorSequence,
					Rotation = rotation2,
				}),
			}),
		}),
	})
end

function IconWithHoldAnimation(props)
	local layoutOrder = props.layoutOrder
	local size = props.size
	local position = props.position
	local anchorPoint = props.anchorPoint
	local progress = props.progress
	local icon = props.icon
	local iconSize = props.iconSize

	local animationValues = useAnimationValues(progress)

	local size2, setSize = React.useBinding(iconSize)
	React.useEffect(function()
		setSize(iconSize)
	end, { iconSize })

	local tokens = useTokens()
	local default = tokens.Color.Content.Default

	return React.createElement("Frame", {
		LayoutOrder = layoutOrder,
		Size = size,
		Position = position,
		AnchorPoint = anchorPoint,
		BackgroundTransparency = 1,
	}, {
		AnimationFrame = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
		}, {
			UIScale = React.createElement("UIScale", { Scale = animationValues.scale }),
			RingFrame = React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1,
			}, {
				RingScale = React.createElement("UIScale", { Scale = animationValues.ringScale }),
				Progress = React.createElement(CircularProgress, {
					size = UDim2.fromScale(1, 1),
					progress = progress,
				}),
			}),
			IconFrame = React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1,
			}, {
				Icon = if not isBuilderIcon(icon)
					then React.createElement("ImageLabel", {
						Image = icon,
						BackgroundTransparency = 1,
						ImageColor3 = default.Color3,
						ImageTransparency = default.Transparency,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(iconSize, iconSize),
					})
					else React.createElement(Icon, {
						name = icon,
						size = size2,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
					}),
			}),
		}),
	})
end

return IconWithHoldAnimation