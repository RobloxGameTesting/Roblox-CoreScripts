local StarterGui = game:GetService("StarterGui")

local CoreGuiCommon = script:FindFirstAncestor("CoreGuiCommon")
local parent = CoreGuiCommon.Parent
local Constants = require(CoreGuiCommon.Constants)

local CachedPolicyService = require(parent.CachedPolicyService)
local Foundation = require(parent.Foundation)
local Motion = require(parent.Motion)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local FFlagUseNewHurtOverlayImage = require(CoreGuiCommon.Flags).FFlagUseNewHurtOverlayImage
local FFlagUseNewHurtOverlayAnimation = require(CoreGuiCommon.Flags).FFlagUseNewHurtOverlayAnimation

local GetLocalHumanoidStore = require(CoreGuiCommon.Stores).GetLocalHumanoidStore
local Image = Foundation.Image

local color = Color3.fromRGB(187, 0, 4)
local white = Color3.new(1, 1, 1)

local states = {
	showOverlay = Motion.createState({
		size = if FFlagUseNewHurtOverlayAnimation then nil else UDim2.fromScale(1.5, 1.5),
		transparency = 0,
	}, {
		default = Motion.transition(Motion.TransitionPreset.Default, {
			duration = if FFlagUseNewHurtOverlayAnimation then 0.1 else 0,
		}),
	}),
	hideOverlay = Motion.createState({
		size = if FFlagUseNewHurtOverlayAnimation then nil else UDim2.fromScale(3, 3),
		transparency = 1,
	}, {
		default = Motion.transition(Motion.TransitionPreset.Default, {
			duration = if FFlagUseNewHurtOverlayAnimation then 0.5 else 0.3,
		}),
	}),
}

function HurtOverlay(props)
	local mockStarterGui = props.mockStarterGui or StarterGui
	local motion, fn = Motion.useMotion(states.hideOverlay)

	local state, setState = React.useState(mockStarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Health))

	local signalState = SignalsReact.useSignalState(GetLocalHumanoidStore)
	local ref = React.useRef(signalState.getHealthValue(false))

	React.useEffect(function()
		local effect = Signals.createEffect(function(p)
			local healthValue = signalState.getHealthValue(p)
			local current = ref.current
			ref.current = healthValue

			if
				not healthValue.health
				or not healthValue.maxHealth
				or not current.health
				or healthValue.isDead and current.isDead
			then
				return
			end

			local healthDifference = current.health - healthValue.health
			if healthDifference / healthValue.maxHealth < Constants.HealthPercentForOverlay then
				return
			end

			fn(states.showOverlay, {
				onAnimationComplete = function(p)
					if p == true then
						fn(states.hideOverlay)
					end
				end,
			})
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

	local image = FFlagUseNewHurtOverlayImage and "rbxasset://textures/ui/TopBar/HurtOverlayAsset.png"
		or "rbxasset://textures/ui/TopBar/WhiteOverlayAsset.png"
	local color2 = color
	if CachedPolicyService:IsSubjectToChinaPolicies() then
		color2 = white
	end

	if state then
		return (React.createElement(Image, {
			tag = "anchor-center-center position-center-center",
			testId = "hurt-overlay",
			Image = image,
			imageStyle = motion.transparency:map(function(transparency)
				return {
					Color3 = color2,
					Transparency = transparency,
				}
			end),
			ScaleType = Enum.ScaleType.Crop,
			Size = if FFlagUseNewHurtOverlayAnimation then UDim2.fromScale(1, 1) else motion.size,
		}))
	end
	return nil
end

return React.memo(HurtOverlay)