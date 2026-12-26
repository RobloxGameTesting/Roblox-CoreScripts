local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Services = require(Foundation.Utility.Wrappers.Services)
local GuiService = Services.GuiService
local RunService = Services.RunService

local ControlState = require(Foundation.Enums.ControlState)
local Flags = require(Foundation.Utility.Flags)

local InputMode = require(Foundation.Utility.Input.InputMode)

local getSelectionEntryDirection = require(script.Parent.getSelectionEntryDirection)
local useSliderCaptureKeys = require(script.Parent.useSliderCaptureKeys)

local useSliderDirectionalInput = require(script.Parent.useSliderDirectionalInput)
local useSliderThumbs = require(script.Parent.useSliderThumbs)

local function isCoreSelected(current) -- 1 equivalent call inferred from this helper
	if current == nil or GuiService.SelectedObject == current then
		return false
	end
	local success, result = pcall(function()
		return GuiService.SelectedCoreObject
	end)
	return success and result == current
end

local function getSelection(coreSelected: boolean) -- 4 equivalent calls inferred from this helper
	return if coreSelected then GuiService.SelectedCoreObject else GuiService.SelectedObject
end

local function setSelection(flag: boolean, current) -- 4 equivalent calls inferred from this helper
	if flag then
		GuiService.SelectedCoreObject = current
	else
		GuiService.SelectedObject = current
	end
end

local function useSliderCapture(data)
	local v = if Flags.FoundationSliderSharedCapture then data.thumbCount else #data.thumbs

	local controlState, setControlState = React.useState(ControlState.Initialize)
	local state, setState = React.useState(false)
	local activeIndex, setActiveIndex = React.useState(1)
	local activeThumbIndex = math.min(activeIndex, v)

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(false)
	local ref4 = React.useRef(false)
	local ref5 = if Flags.FoundationSliderSharedCapture then React.useRef(false) else nil
	local ref6 = React.useRef(data.lastInputMode)

	local isSelected = state or controlState == ControlState.Selected or controlState == ControlState.SelectedPressed

	local callback = React.useCallback(function()
		if not state then
			setState(true)
		elseif v > 1 then
			setActiveIndex(activeThumbIndex % v + 1)
		end
	end, { state, v, activeThumbIndex })
	useSliderCaptureKeys(data.isListeningForCaptureKeys ~= false and isSelected and not data.isDisabled, callback)

	local startCapture = if Flags.FoundationSliderSharedCapture
		then React.useCallback(function()
			setState(true)
		end, {})
		else nil

	local endCapture = if Flags.FoundationSliderSharedCapture
		then React.useCallback(function()
			setState(false)
		end, {})
		else nil

	local onExit = React.useCallback(function()
		if data.onExit then
			data.onExit()
		end
		setState(false)
		if Flags.FoundationSliderSharedCapture then
			setSelection(ref5.current, ref.current) -- inferred equivalent call
		else
			GuiService.SelectedObject = ref.current
		end
	end, { data.onExit })

	React.useEffect(function()
		if data.isDisabled then
			setState(false)
		end
	end, { data.isDisabled })

	React.useEffect(function()
		local flag = data.lastInputMode ~= ref6.current
		ref6.current = data.lastInputMode

		if state and flag and data.lastInputMode ~= nil and data.lastInputMode ~= InputMode.Directional then
			setState(false)
		end
	end, { state, data.lastInputMode })

	React.useEffect(function()
		if state == ref4.current then
			return
		end
		ref4.current = state
		if state then
			if data.onCaptureStarted then
				data.onCaptureStarted()
			end
		elseif data.onCaptureEnded then
			data.onCaptureEnded()
		end
	end, { state, data.onCaptureStarted, data.onCaptureEnded })

	local ref7 = React.useRef(data.onCaptureEnded)
	ref7.current = data.onCaptureEnded
	React.useEffect(function()
		return function()
			if ref4.current and ref7.current then
				ref7.current()
			end
		end
	end, {})

	React.useEffect(function()
		if data.rootRef == nil then
			return
		end

		local function redirectDragSelection() -- 1 equivalent call inferred from this helper
			local selectedObject = GuiService.SelectedObject
			local v = selectedObject == data.rootRef.current
				or selectedObject ~= nil
					and data.rootRef.current ~= nil
					and selectedObject:IsDescendantOf(data.rootRef.current)
					and selectedObject ~= ref.current
					and selectedObject ~= ref2.current

			if v then
				GuiService.SelectedObject = ref.current
			end
		end
		redirectDragSelection() -- inferred equivalent call

		local selectedObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedObject")
			:Connect(redirectDragSelection)
		return function()
			selectedObjectChangedConnection:Disconnect()
		end
	end, { data.rootRef })

	React.useEffect(function()
		if not state then
			return
		end

		local coreSelected = if Flags.FoundationSliderSharedCapture then isCoreSelected(ref.current) else nil -- inferred equivalent call

		if Flags.FoundationSliderSharedCapture then
			ref5.current = coreSelected
		end
		local current = if Flags.FoundationSliderSharedCapture then ref2.current or ref.current else ref2.current
		if Flags.FoundationSliderSharedCapture then
			setSelection(coreSelected, current) -- inferred equivalent call
		else
			GuiService.SelectedObject = current
		end

		local heartbeatConnection
		local v
		if Flags.FoundationSliderSharedCapture then
			v = getSelection(coreSelected) ~= current -- inferred equivalent call
		else
			v = GuiService.SelectedObject ~= current
		end
		if v then
			local count = 0
			heartbeatConnection = RunService.Heartbeat:Connect(function()
				count += 1
				local v

				if Flags.FoundationSliderSharedCapture then
					setSelection(coreSelected, current) -- inferred equivalent call
					v = getSelection(coreSelected) == current -- inferred equivalent call
				else
					GuiService.SelectedObject = current
					v = GuiService.SelectedObject == current
				end
				if (v or count >= 10) and heartbeatConnection then
					heartbeatConnection:Disconnect()
					heartbeatConnection = nil
				end
			end)
		end

		local propertyName = Flags.FoundationSliderSharedCapture and coreSelected and "SelectedCoreObject"
			or "SelectedObject"

		local connection = GuiService:GetPropertyChangedSignal(propertyName):Connect(function()
			local v
			if Flags.FoundationSliderSharedCapture then
				v = getSelection(coreSelected) ~= current -- inferred equivalent call
			else
				v = GuiService.SelectedObject ~= ref2.current
			end
			if v and heartbeatConnection == nil then
				setState(false)
			end
		end)
		return function()
			connection:Disconnect()
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
			end

			if Flags.FoundationSliderSharedCapture then
				if current ~= nil and getSelection(coreSelected) == current then -- inferred equivalent call
					setSelection(coreSelected, ref.current) -- inferred equivalent call
				end
			elseif current ~= nil and GuiService.SelectedObject == current then
				GuiService.SelectedObject = ref.current
			end
		end
	end, { state })

	local v2 = if Flags.FoundationSliderSharedCapture
		then React.useMemo(function()
			return {
				getValue = function()
					return data.getValue(activeThumbIndex)
				end,
				onStep = function(dt: number)
					data.onStep(activeThumbIndex, dt)
				end,
				onExit = onExit,
			}
		end, { data.getValue, data.onStep, activeThumbIndex, onExit })
		else React.useMemo(
			function()
				return {
					getValue = function()
						return data.thumbs[activeThumbIndex].value:getValue()
					end,
					onStep = function(dt: number)
						data.updateThumbValue(
							activeThumbIndex,
							data.clampToNeighbors(activeThumbIndex, dt)
						)
					end,
					onExit = onExit,
				}
			end,
			{ data.thumbs, activeThumbIndex, data.updateThumbValue, data.clampToNeighbors, onExit }
		)

	useSliderDirectionalInput(
		state and not data.isDisabled,
		data.step,
		data.range,
		data.isVertical,
		v2
	)

	local onStateChanged = React.useCallback(function(p)
		setControlState(p)

		local isSelected = p == ControlState.Selected or p == ControlState.SelectedPressed
		if v > 1 and isSelected and not ref3.current then
			setActiveIndex(if getSelectionEntryDirection(data.isVertical) < 0 then v else 1)
		end
		ref3.current = isSelected
	end, { v, data.isVertical })

	return {
		controlState = controlState,
		isCaptured = state,
		isSelected = isSelected,
		activeThumbIndex = activeThumbIndex,
		setActiveIndex = setActiveIndex,
		onStateChanged = onStateChanged,
		startCapture = startCapture,
		endCapture = endCapture,
		focusTargetRef = ref,
		captureTargetRef = ref2,
	}
end

return useSliderCapture