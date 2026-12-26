local StarterGui = game:GetService("StarterGui")

local CoreGuiCommon = script:FindFirstAncestor("CoreGuiCommon")
local parent = CoreGuiCommon.Parent

local Constants = require(CoreGuiCommon.Constants)

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local GetLocalHumanoidStore = require(CoreGuiCommon.Stores).GetLocalHumanoidStore
local View = Foundation.View
local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation
local useTokens = Foundation.Hooks.useTokens
local HealthBarColors = Constants.HealthBarColors

local function getHealthBarColor(x)
	if x <= HealthBarColors.Red.Fraction then
		return HealthBarColors.Red.Color
	elseif HealthBarColors.Green.Fraction <= x then
		return HealthBarColors.Green.Color
	end

	local sum = Vector3.zero
	local sum2 = 0
	for _, healthBarColor in HealthBarColors do
		local vector3 = Vector3.new(healthBarColor.Color.R, healthBarColor.Color.G, healthBarColor.Color.B)
		local fraction = healthBarColor.Fraction
		local difference = x - fraction
		if difference == 0 then
			return Color3.new(vector3.X, vector3.Y, vector3.Z)
		end
		local v = 1 / (difference * difference)
		sum += v * vector3
		sum2 += v
	end

	local vector = sum / sum2
	return Color3.new(vector.X, vector.Y, vector.Z)
end

local function HealthBar(props)
	local mockStarterGui = props.mockStarterGui or StarterGui

	local tokens = useTokens()
	local deviceOrientation = useDeviceOrientation()
	local signalState = SignalsReact.useSignalState(GetLocalHumanoidStore)

	local state, setState = React.useState(mockStarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Health))

	local state2, setState2 = React.useBinding(Constants.InitialHealth)
	local state3, setState3 = React.useBinding(Constants.InitialHealth)
	local state4, setState4 = React.useBinding(false)

	local mapped = React.joinBindings({ state2, state3, state4 }):map(function(list)
		local item = list[1]
		local item2 = list[2]
		local item3 = list[3]

		local clamped = 1
		if item3 then
			clamped = 0
		elseif item2 > 0 then
			clamped = math.clamp(item / item2, 0, 1)
		end

		return clamped
	end)

	local visible = React.joinBindings({ state2, state3 }):map(function(list)
		return list[1] < list[2]
	end)

	React.useEffect(function()
		local effect = Signals.createEffect(function(p)
			local healthValue = signalState.getHealthValue(p)

			setState2(healthValue.health or Constants.InitialHealth)
			setState3(healthValue.maxHealth or Constants.InitialHealth)
			setState4(healthValue.isDead or false)
		end)

		local coreGuiChangedSignalConnection = mockStarterGui.CoreGuiChangedSignal:Connect(
			function(coreGuiType, flag: boolean)
				if coreGuiType == Enum.CoreGuiType.Health or coreGuiType == Enum.CoreGuiType.All then
					setState(flag)
				end
			end
		)

		return function()
			effect()
			coreGuiChangedSignalConnection:Disconnect()
		end
	end, { signalState })

	if state then
		return (React.createElement(View, {
			tag = "anchor-top-right position-top-right",
			Visible = visible,
			Size = UDim2.fromOffset(
				if deviceOrientation == RobloxAppEnums.DeviceOrientationMode.Portrait then tokens.Size.Size_2000 else tokens.Size.Size_3000,
				tokens.Size.Size_400
			),
			LayoutOrder = props.layoutOrder,
			testId = "health-bar",
		}, {
			HealthBar = React.createElement(View, {
				tag = "bg-surface-300 radius-medium size-full",
				backgroundStyle = {
					Color3 = tokens.Color.Extended.Gray.Gray_700.Color3,
					Transparency = 0.2,
				},
				stroke = {
					Thickness = tokens.Stroke.Thicker,
					Transparency = 0.2,
					BorderStrokePosition = Enum.BorderStrokePosition.Outer,
				},
				Position = UDim2.fromScale(0, 0.5),
				AnchorPoint = Vector2.new(0, 0.5),
			}, {
				Fill = React.createElement(View, {
					tag = "anchor-left-center radius-medium",
					backgroundStyle = mapped:map(function(value)
						return {
							Color3 = getHealthBarColor(value),
							Transparency = 0,
						}
					end),
					Size = mapped:map(function(xScale)
						return UDim2.fromScale(xScale, 1)
					end),
					testId = "health-bar-fill",
				}),
			}),
		}))
	end
	return nil
end

return React.memo(HealthBar)