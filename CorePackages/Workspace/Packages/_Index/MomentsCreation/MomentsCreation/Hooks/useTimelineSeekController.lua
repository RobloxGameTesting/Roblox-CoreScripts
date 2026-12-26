local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)

local GuiService = game:GetService("GuiService")

local useCallback = React.useCallback
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets

local computeSeekFraction = require(MomentsCreation.Utils.computeSeekFraction)
local FFlagMomentsTTSScrubberDragInOverlay = require(MomentsCreation.Flags.FFlagMomentsTTSScrubberDragInOverlay)
local FFlagMomentsScrubberSeekOnRelease = require(MomentsCreation.Flags.FFlagMomentsScrubberSeekOnRelease)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local uiDragDetectorFixEventPositionEnabled = game:GetEngineFeature("UIDragDetectorFixEventPositionEnabled")

local function useTimelineSeekController(data, callback, flag: boolean, flag2: boolean)
	local ref = useRef(nil)
	local ref2 = useRef(nil)

	local ref3
	if FFlagMomentsTTSScrubberDragInOverlay then
		ref3 = useRef(nil)
	end
	local ref4 = useRef(false)
	local ref5 = useRef(false)

	local ref6
	local get
	local set
	if FFlagMomentsScrubberSeekOnRelease then
		ref6 = useRef(nil)

		local result = useMemo(function()
			local signal, set = Signals.createSignal(nil)
			return { get = signal, set = set }
		end, {})
		get = result.get
		set = result.set
	end

	local deviceInsets = useDeviceInsets()

	local callback2 = useCallback(function(p: number)
		local current = ref.current
		if not current then
			return
		end
		local seekFraction = computeSeekFraction(p, current.AbsolutePosition.X, current.AbsoluteSize.X)
		local duration = data.getDuration(false)
		local current2 = seekFraction * duration
		if FFlagMomentsScrubberSeekOnRelease and set and ref6 then
			set(seekFraction)
			ref6.current = current2
			return
		end
		data.seek(current2)
		if callback then
			callback(current2)
		end
	end, { data, callback, set })

	local callback3 = useCallback(function(vector2: Vector2)
		if uiDragDetectorFixEventPositionEnabled then
			return vector2.X
		end
		local guiInset = GuiService:GetGuiInset()
		return vector2.X - (guiInset.X + deviceInsets.left)
	end, { deviceInsets })

	local callback4 = useCallback(function()
		if data.getIsPlaying(false) then
			ref5.current = true
			data.toggle()
		end
	end, { data })

	local callback5 = useCallback(function(vector2: Vector2)
		ref4.current = true

		if flag2 then
			return
		end
		callback4()
		callback2(callback3(vector2))
	end, { callback4, callback2, callback3, flag2 })

	local callback6 = useCallback(function(vector2: Vector2)
		if not ref4.current then
			return
		end
		if flag2 then
			callback4()
		end
		callback2(callback3(vector2))
	end, { callback4, callback2, callback3, flag2 })

	local callback7 = useCallback(function()
		if not ref4.current then
			return
		end
		ref4.current = false
		if FFlagMomentsScrubberSeekOnRelease and ref6 and set then
			local current = ref6.current
			ref6.current = nil
			if current ~= nil then
				data.seek(current)
				if callback then
					callback(current)
				end
			end
			set(nil)
		end
		if ref5.current and not data.getIsPlaying(false) then
			data.toggle()
		end
		ref5.current = false
	end, { data, callback, set })

	useEffect(function()
		if not flag then
			return
		end
		local current = ref2.current
		if current == nil then
			return
		end
		local connections = {
			current.DragStart:Connect(callback5),
			current.DragContinue:Connect(callback6),
			current.DragEnd:Connect(callback7),
		}
		if FFlagMomentsTTSScrubberDragInOverlay and ref3 then
			local refCurrent = ref3.current
			if refCurrent ~= nil then
				table.insert(connections, refCurrent.DragStart:Connect(callback5))
				table.insert(connections, refCurrent.DragContinue:Connect(callback6))
				table.insert(connections, refCurrent.DragEnd:Connect(callback7))
			end
		end
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { flag, callback5, callback6, callback7 })

	return {
		containerRef = ref,
		dragDetectorRef = ref2,
		playheadDragDetectorRef = ref3,
		getDragFraction = get,
	}
end

return useTimelineSeekController