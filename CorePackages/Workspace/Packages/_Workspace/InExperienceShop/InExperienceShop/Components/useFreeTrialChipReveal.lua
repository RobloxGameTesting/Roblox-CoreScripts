local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)

local FFlagFreeTrialChipBuyAnimation = require(InExperienceShop.Flags.FFlagFreeTrialChipBuyAnimation)

game:DefineFastInt("FreeTrialChipRevealDurationMs", 300)

local function easeOut(value: number) -- 1 equivalent call inferred from this helper
	return TweenService:GetValue(math.clamp(value, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
end

local function useFreeTrialChipReveal(flag: boolean, current: string?)
	local revealLayer, setRevealLayer = React.useState(nil)
	local state, setState = React.useState(nil)
	local ref = React.useRef(nil)
	ref.current = state

	local ref2 = React.useRef(true)
	local ref3 = React.useRef(nil)

	local ref4 = React.useRef(false)
	local isSettled, setIsSettled = React.useState(false)
	local ref5 = React.useRef(nil)
	local ref6 = React.useRef(nil)
	local ref7 = React.useRef(nil)

	React.useEffect(function()
		if not flag then
			ref3.current = nil
			ref4.current = false
			ref2.current = true
			setRevealLayer(nil)
			setState(nil)
			setIsSettled(false)
			return
		end

		local current = ref5.current
		local layerCollector = if current ~= nil then current:FindFirstAncestorWhichIsA("LayerCollector") else nil
		if layerCollector == nil or game:GetFastInt("FreeTrialChipRevealDurationMs") <= 0 then
			setIsSettled(true)
		else
			setRevealLayer(layerCollector)
		end
	end, { flag, setRevealLayer, setState, setIsSettled })

	React.useEffect(function()
		local current = ref7.current
		if isSettled or revealLayer == nil or current == nil then
			return
		end

		local function publishRevealChipSize(current: Vector2)
			local refCurrent = ref.current
			if refCurrent ~= nil and (current.X <= 0 or current.Y <= 0) then
				return
			end
			local current2 = ref3.current

			if current2 ~= nil and current.X == current2.X and current.Y == current2.Y then
				return
			end
			if current2 ~= nil then
				ref3.current = nil
				ref4.current = false
				ref2.current = true
			end
			ref.current = current
			setState(current)
		end

		publishRevealChipSize(current.AbsoluteSize)
		local absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			publishRevealChipSize(current.AbsoluteSize)
		end)
		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { isSettled, revealLayer, setState })

	local flag2 = state ~= nil
	React.useEffect(function()
		local current = ref7.current
		local refCurrent = ref6.current
		if isSettled or not flag2 or revealLayer == nil or current == nil or refCurrent == nil then
			return
		end

		local revealLayer2 = revealLayer
		local function getRestPosition() -- 2 equivalent calls inferred from this helper
			return refCurrent.AbsolutePosition - revealLayer2.AbsolutePosition
		end

		local freeTrialChipRevealDurationMs = game:GetFastInt("FreeTrialChipRevealDurationMs")

		local x = revealLayer2.AbsoluteSize.X
		current.Position = UDim2.fromOffset(x, getRestPosition().Y) -- inferred equivalent call

		local sum = 0
		local heartbeatConnection
		heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
			sum += dt * 1000
			local restPosition = getRestPosition() -- inferred equivalent call
			local v = if freeTrialChipRevealDurationMs > 0 then easeOut(sum / freeTrialChipRevealDurationMs) else 1 -- inferred equivalent call
			current.Position = UDim2.fromOffset(x + (restPosition.X - x) * v, restPosition.Y)

			if sum >= freeTrialChipRevealDurationMs then
				if heartbeatConnection ~= nil then
					heartbeatConnection:Disconnect()
				end
				ref3.current = nil
				ref2.current = true
				setIsSettled(true)
			end
		end)

		return function()
			if heartbeatConnection ~= nil then
				heartbeatConnection:Disconnect()
			end
		end
	end, { isSettled, flag2, revealLayer, setIsSettled })

	if FFlagFreeTrialChipBuyAnimation then
		local ref8 = React.useRef(nil)
		React.useLayoutEffect(function()
			if current == nil or not flag then
				ref8.current = nil
				return
			end

			local refCurrent = ref8.current
			ref8.current = current
			if refCurrent == nil or refCurrent == current then
				return
			end

			local current2 = ref5.current
			local layerCollector = if current2 ~= nil then current2:FindFirstAncestorWhichIsA("LayerCollector") else nil
			if layerCollector == nil or game:GetFastInt("FreeTrialChipRevealDurationMs") <= 0 then
				return
			end
			ref3.current = ref.current
			ref4.current = true
			ref2.current = false
			setRevealLayer(layerCollector)
			setIsSettled(false)
		end, { flag, current, setRevealLayer, setIsSettled })
	end

	return {
		isSettled = isSettled,
		revealLayer = revealLayer,
		revealChipSize = state,
		revealSizeIsOwnRef = ref2,
		sampleOnSettleRef = ref4,
		slotRef = ref5,
		placeholderRef = ref6,
		revealRef = ref7,
	}
end

return useFreeTrialChipReveal