local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Icon = Foundation.Icon
local View = Foundation.View
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize

local function fadeStyle(opacity, color: Color3, transparency: number?) -- 4 equivalent calls inferred from this helper
	local transparency2 = transparency or 0
	return opacity:map(function(value: number)
		return { Color3 = color, Transparency = 1 - (1 - transparency2) * value }
	end)
end

local function renderCorner() -- 3 equivalent calls inferred from this helper
	return React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) })
end

local function renderPressArea(inputBegan)
	return React.createElement("Frame", {
		Active = true,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		[React.Event.InputBegan] = inputBegan,
	})
end

local function renderHoldButton(tokens, opacity, name: string, position: UDim2, inputBegan, testId: string)
	return React.createElement(View, {
		tag = "anchor-bottom-right",
		Position = position,
		Size = UDim2.fromOffset(56, 56),
		backgroundStyle = fadeStyle(opacity, tokens.Color.Surface.Surface_0.Color3, 0.35), -- inferred equivalent call
		testId = testId,
	}, {
		Corner = renderCorner(), -- inferred equivalent call
		Icon = React.createElement(Icon, {
			name = name,
			size = IconSize.Medium,
			style = fadeStyle(opacity, tokens.Color.Content.Emphasis.Color3, tokens.Color.Content.Emphasis.Transparency), -- inferred equivalent call

			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
		}),
		PressArea = renderPressArea(inputBegan),
	})
end

local function WorldTouchControlsView(props)
	local tokens = Foundation.Hooks.useTokens()
	local area = props.area
	if not props.isVisible or area == nil or area.Width <= 0 or area.Height <= 0 then
		return nil
	end
	local v = props.stickRadius * 2
	return React.createElement(View, {
		Position = UDim2.fromOffset(area.Min.X, area.Min.Y),
		Size = UDim2.fromOffset(area.Width, area.Height),
		testId = "WorldTouchControls",
	}, {
		Stick = React.createElement(View, {
			tag = "anchor-bottom-left",
			Position = UDim2.new(0, 24, 1, -24),
			Size = UDim2.fromOffset(v, v),
			backgroundStyle = fadeStyle(props.opacity, tokens.Color.Surface.Surface_0.Color3, 0.5), -- inferred equivalent call
			testId = "WorldTouchControls.Stick",
		}, {
			Corner = renderCorner(), -- inferred equivalent call
			Knob = React.createElement(View, {
				tag = "anchor-center-center",
				Position = props.knobOffset:map(function(vector: Vector2)
					return UDim2.new(0.5, vector.X, 0.5, vector.Y)
				end),
				Size = UDim2.fromOffset(48, 48),
				backgroundStyle = fadeStyle(props.opacity, tokens.Color.Content.Emphasis.Color3, 0.15), -- inferred equivalent call
				testId = "WorldTouchControls.Knob",
			}, { Corner = renderCorner() }), -- inferred equivalent call
			PressArea = renderPressArea(props.onStickInputBegan),
		}),
		Raise = renderHoldButton(
			tokens,
			props.opacity,
			IconName.ChevronLargeUp,
			UDim2.new(1, -24, 1, -92),
			props.onRaiseInputBegan,
			"WorldTouchControls.Raise"
		),
		Lower = renderHoldButton(
			tokens,
			props.opacity,
			IconName.ChevronLargeDown,
			UDim2.new(1, -24, 1, -24),
			props.onLowerInputBegan,
			"WorldTouchControls.Lower"
		),
	})
end

return WorldTouchControlsView