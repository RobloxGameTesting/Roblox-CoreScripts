local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local EditProfileBackground = require(parent.EditProfileBackground)

local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local DisplayBackground = EditProfileBackground.DisplayBackground

local AnimatedCallout = require(script.Parent.AnimatedCallout)
local useRevealProgress = require(script.Parent.useRevealProgress)
local TapTargets = require(script.Parent.Parent.AvatarSpin.TapTargets)

local PIN_HIT_SIZE = TapTargets.PIN_HIT_SIZE

local udim = UDim2.fromOffset(-1000, -1000)

local function renderPin(pinItemId: string, props)
	local mapped = props.pinStates:map(function(value)
		return value[pinItemId]
	end)
	return React.createElement(View, {
		tag = "anchor-center-center",
		testId = `InspectAvatarPin_{pinItemId}`,
		Size = UDim2.fromOffset(PIN_HIT_SIZE, PIN_HIT_SIZE),
		Position = mapped:map(function(value)
			return if value then UDim2.fromOffset(value.position.X, value.position.Y) else udim
		end),
		Visible = mapped:map(function(value)
			return value ~= nil and value.opacity > 0
		end),
		onActivated = function()
			props.onPinActivated(pinItemId)
		end,
		stateLayer = { affordance = StateLayerAffordance.None },
	}, {
		Dot = React.createElement(View, {
			tag = "position-center-center anchor-center-center radius-circle",
			Size = mapped:map(function(value): UDim2
				local v = if value and value.isFocused then 14 else 10
				return UDim2.fromOffset(v, v)
			end),
			backgroundStyle = mapped:map(function(value)
				return {
					Color3 = if value and value.isFocused then props.focusColor else props.pinColor,
					Transparency = if value then 1 - value.opacity else 1,
				}
			end),
			stroke = {
				Color = props.pinRingColor,
				Thickness = 2,
				Transparency = mapped:map(function(value)
					return if value then 1 - value.opacity * 0.5 else 1
				end),
			},
		}),
	})
end

local function renderHint(props)
	return React.createElement(View, {
		tag = "row align-y-center gap-xsmall anchor-bottom-center auto-xy padding-x-medium padding-y-xsmall radius-circle bg-over-media-0",
		Position = UDim2.new(0.5, 0, 1, -16),
		ZIndex = 7,
		testId = "InspectAvatarSpinHint",
	}, {
		Icon = React.createElement(Icon, {
			name = IconName.HandDualArrows,
			size = IconSize.Small,
			LayoutOrder = 1,
		}),
		Label = React.createElement(Text, {
			tag = "auto-xy text-label-small content-emphasis",
			Text = props.hintText,
			LayoutOrder = 2,
		}),
	})
end

local function SpinnableAvatarViewportView(props)
	local pins = {}
	for _, pinItemId in props.pinItemIds do
		pins[`Pin_{pinItemId}`] = renderPin(pinItemId, props)
	end

	local ids = {}
	for _, callout in props.callouts do
		table.insert(ids, callout.id)
	end
	local revealProgress = useRevealProgress({
		ids = ids,
		isShown = props.areCalloutsShown,
		staggerSeconds = 0.045,
		isInstant = props.reduceMotion,
	})

	local children = {}
	local children2 = {}
	for _, callout in props.callouts do
		local function animated(layer: string) -- 2 equivalent calls inferred from this helper
			return {
				callout = callout,
				reveal = revealProgress.progress,
				settledReveal = revealProgress.settled[callout.id],
				pinStates = props.pinStates,
				layer = layer,
				leaderColor = props.pinColor,
			}
		end
		children[`Leader_{callout.id}`] = React.createElement(AnimatedCallout, animated("leader")) -- inferred equivalent call
		children2[`Card_{callout.id}`] = React.createElement(AnimatedCallout, animated("card")) -- inferred equivalent call
	end

	return React.createElement(View, {
		testId = "SpinnableAvatarViewportView",
		Size = if props.showScene then UDim2.new(1, 0, 0, props.height) else UDim2.fromScale(1, 1),
		ZIndex = 2,
	}, {
		Scene = if props.showScene
			then React.createElement(DisplayBackground, {
				height = props.height,
				userId = props.userId,
				userThumbnail = props.userThumbnail,
				onSceneReady = props.onSceneReady,
			})
			else nil,

		InputLayer = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Active = true,
			Selectable = false,
			ZIndex = 3,
			[React.Event.InputBegan] = props.onInputBegan,
		}),
		Leaders = React.createElement(
			View,
			{ tag = "size-full", ZIndex = 4 },
			children
		),
		Pins = React.createElement(
			View,
			{ tag = "size-full", ZIndex = 5 },
			pins
		),
		Cards = React.createElement(
			View,
			{ tag = "size-full", ZIndex = 6 },
			children2
		),
		Hint = if props.showHint then renderHint(props) else nil,
	})
end

return SpinnableAvatarViewportView