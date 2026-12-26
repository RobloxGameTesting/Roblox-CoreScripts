local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local useAnimatedBinding = ReactOtter.useAnimatedBinding
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef

local Constants = require(MomentsCreation.Constants)

local SegmentSelectorWidth = Constants.AudioWaveform.SegmentSelectorWidth

local function useMusicEditorController(flag: boolean, callback, callback2, callback3, p, p2: number)
	local ref = useRef(nil)
	local ref2 = useRef(nil)
	local waveformPosition, fn = useAnimatedBinding(0)
	local ref3 = useRef(nil)

	local callback4 = useCallback(function()
		ref3.current = waveformPosition:getValue()
		callback2()
	end, { callback2 })

	local callback5 = useCallback(function()
		local current = ref.current
		local refCurrent = ref2.current
		if current == nil or refCurrent == nil then
			return
		end

		local current2 = ref3.current or 0
		local ratio = current.DragUDim2.X.Offset / SegmentSelectorWidth
		local ratio2 = refCurrent.AbsoluteSize.X / SegmentSelectorWidth

		if 1 - ratio2 > 0 then
			return
		end

		local clamped = math.clamp(current2 + ratio, 1 - ratio2, 0)
		callback3(p2 * (-clamped / ratio2))
		fn(ReactOtter.instant(clamped))
	end, { p2, callback3 })

	local callback6 = useCallback(function()
		ref3.current = nil
		callback()
	end, { callback })

	useEffect(function()
		if not flag then
			return
		end

		local connections = {}
		local current = ref.current
		if current ~= nil then
			table.insert(connections, current.DragStart:Connect(callback4))
			table.insert(connections, current.DragContinue:Connect(callback5))
			table.insert(connections, current.DragEnd:Connect(callback6))
		end

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { flag, callback4, callback5, callback6 })

	useEffect(function()
		local current = ref2.current
		if current == nil or p2 <= 0 then
			return
		end

		local ratio = current.AbsoluteSize.X / SegmentSelectorWidth
		fn(ReactOtter.instant(-p.startTime / p2 * ratio))
	end, { p.startTime, p2 })

	return {
		waveformRef = ref,
		waveformPosition = waveformPosition,
		waveformDisplayRef = ref2,
	}
end

return useMusicEditorController