local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationEventNameEnum = require(parent.FocusNavigationUtils).FocusNavigationEventNameEnum

local steps = {
	[Enum.KeyCode.DPadUp] = -1,
	[Enum.KeyCode.Up] = -1,
	[Enum.KeyCode.DPadDown] = 1,
	[Enum.KeyCode.Down] = 1,
}

local steps2 = {
	[Enum.KeyCode.PageUp] = -1,
	[Enum.KeyCode.LeftBracket] = -1,
	[Enum.KeyCode.PageDown] = 1,
	[Enum.KeyCode.RightBracket] = 1,
}

local function resolvePageStep(keyCode)
	local step = steps[keyCode]
	if step then
		return { step = step, onlyAtEdge = true }
	end
	local step2 = steps2[keyCode]
	if step2 then
		return { step = step2, onlyAtEdge = false }
	end
	return nil
end

local function resolveThumbstickStep(y: number): number? -- 2 equivalent calls inferred from this helper
	if y >= 0.7 then
		return -1
	elseif y <= -0.7 then
		return 1
	end
	return nil
end

local function isStillHeld(data, UserInputService): boolean
	if data.keyCode == nil then
		for _, v in UserInputService:GetGamepadState(data.inputType) do
			if v.KeyCode == Enum.KeyCode.Thumbstick1 then
				return resolveThumbstickStep(v.Position.Y) == data.step -- inferred equivalent call
			end
		end
		return false
	elseif data.inputType == Enum.UserInputType.Keyboard then
		return UserInputService:IsKeyDown(data.keyCode)
	end
	return UserInputService:IsGamepadButtonDown(data.inputType, data.keyCode)
end

local function advanceHeld(state, lastSelection, unmovedSince: number): boolean -- 1 equivalent call inferred from this helper
	if lastSelection ~= state.lastSelection then
		state.lastSelection = lastSelection
		state.unmovedSince = unmovedSince
		state.isFirst = false
		return false
	end
	local v = if state.isFirst then 0.25 else 0.6
	if v > unmovedSince - state.unmovedSince then
		return false
	end
	state.unmovedSince = unmovedSince
	state.isFirst = false
	return true
end

local function findNextPageIndex(current, p: number, p2: number)
	local nextPageIndex
	for i in current do
		local product = (i - p) * p2
		if product > 0 and (nextPageIndex == nil or product < (nextPageIndex - p) * p2) then
			nextPageIndex = i
		end
	end
	return nextPageIndex
end

local function getSelection() -- 6 equivalent calls inferred from this helper
	local selectedCoreObject = GuiService.SelectedCoreObject
	if selectedCoreObject then
		return selectedCoreObject, true
	end
	return GuiService.SelectedObject, false
end

local function isNavigationEnabled(flag: boolean) -- 3 equivalent calls inferred from this helper
	if UserInputService:GetFocusedTextBox() ~= nil then
		return false
	end
	return if flag then GuiService.CoreGuiNavigationEnabled else GuiService.GuiNavigationEnabled
end

local function setSelection(lastSelection, selection: boolean) -- 1 equivalent call inferred from this helper
	if selection then
		GuiService.SelectedCoreObject = lastSelection
	else
		GuiService.SelectedObject = lastSelection
	end
end

local function findPageIndex(current, instance)
	if instance == nil then
		return nil
	end
	for k, ancestor in current do
		if instance == ancestor or instance:IsDescendantOf(ancestor) then
			return k
		end
	end
	return nil
end

local function isShownWithin(guiObject, instance): boolean
	local guiObject2 = guiObject
	while guiObject2 and guiObject2 ~= instance do
		if guiObject2:IsA("GuiObject") and not guiObject2.Visible then
			return false
		end
		guiObject2 = guiObject2.Parent
	end
	return guiObject2 == instance
end

local function findFirstSelectable(instance)
	local firstSelectable
	for _, guiObject in instance:GetDescendants() do
		if
			guiObject:IsA("GuiObject")
			and guiObject.Selectable
			and isShownWithin(guiObject, instance)
			and (
				firstSelectable == nil
				or guiObject.AbsolutePosition.Y < firstSelectable.AbsolutePosition.Y
				or guiObject.AbsolutePosition.Y == firstSelectable.AbsolutePosition.Y
					and guiObject.AbsolutePosition.X < firstSelectable.AbsolutePosition.X
			)
		then
			firstSelectable = guiObject
		end
	end

	return firstSelectable
end

local function useSnappingFeedFocusPaging(current)
	local pageFramesRef = current.pageFramesRef
	local ref = React.useRef(current)
	ref.current = current

	local ref2 = React.useRef(nil)

	local result = React.useMemo(function()
		local function pageOnRelease(p: number) -- 2 equivalent calls inferred from this helper
			return function(object)
				object:cancel()
				local eventData = object.eventData
				if
					eventData
					and eventData.UserInputState == Enum.UserInputState.End
					and eventData.UserInputType ~= Enum.UserInputType.Keyboard
				then
					local current = ref2.current
					if current then
						current(p)
					end
				end
			end
		end
		return {
			[FocusNavigationEventNameEnum.ScrollUp] = { handler = pageOnRelease(-1) }, -- inferred equivalent call
			[FocusNavigationEventNameEnum.ScrollDown] = { handler = pageOnRelease(1) }, -- inferred equivalent call
		}
	end, {})

	React.useEffect(function()
		local function getDisplayedPage() -- 3 equivalent calls inferred from this helper
			local displayedIndex = ref.current.getDisplayedIndex()
			return displayedIndex, pageFramesRef.current[displayedIndex]
		end

		local stateSet = {}

		local snappingFeedHiddenSelection = Instance.new("Frame")
		snappingFeedHiddenSelection.Name = "SnappingFeedHiddenSelection"
		snappingFeedHiddenSelection.BackgroundTransparency = 1
		snappingFeedHiddenSelection.BorderSizePixel = 0
		snappingFeedHiddenSelection.Size = UDim2.fromScale(1, 1)

		local function makeSelectable(state) -- 2 equivalent calls inferred from this helper
			state.Selectable = true
			state.SelectionImageObject = snappingFeedHiddenSelection
			stateSet[state] = true
		end
		local lastSelection = getSelection() -- inferred equivalent call
		local lastSelections = {}
		local dict = {}

		local thumbstickStepsByUserInputType = {}

		local dict2 = {}

		local function focusPage(p, selection: boolean) -- 3 equivalent calls inferred from this helper
			local firstSelectable = findFirstSelectable(p)
			if firstSelectable == nil then
				makeSelectable(p) -- inferred equivalent call
			end
			local lastSelection2 = firstSelectable or p
			setSelection(lastSelection2, selection) -- inferred equivalent call

			lastSelection = lastSelection2
			for k in lastSelections do
				lastSelections[k] = lastSelection2
			end
		end

		local instance
		local flag = false
		local flag2 = true
		local lastTime = -math.huge
		local connections = {}
		local function markWatchedPageStale()
			flag2 = true
		end
		local function watch(instance2) -- 1 equivalent call inferred from this helper
			for _, connection in connections do
				connection:Disconnect()
			end
			connections = {}
			instance = instance2
			flag2 = true
			if instance2 then
				table.insert(connections, instance2.DescendantAdded:Connect(markWatchedPageStale))
				table.insert(connections, instance2.DescendantRemoving:Connect(markWatchedPageStale))
			end
		end

		local function updateSelectablePages(selection)
			local instance2
			if UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
				instance2 = select(2, getDisplayedPage())
			end
			if instance2 ~= instance then
				watch(instance2)
			end
			local now = os.clock()
			if instance and (flag2 or now - lastTime >= 0.25) then
				flag2 = false
				lastTime = now
				flag = findFirstSelectable(instance) == nil
			end

			local instance3 = if flag then instance else nil
			if instance3 then
				makeSelectable(instance3) -- inferred equivalent call
			end
			for k in stateSet do
				if k ~= selection and k ~= instance3 then
					k.Selectable = false
					k.SelectionImageObject = nil
					stateSet[k] = nil
				end
			end
		end

		local function pageFrom(p: number, step: number, selection: boolean)
			if not isNavigationEnabled(selection) then -- inferred equivalent call
				return
			end
			local nextPageIndex = findNextPageIndex(pageFramesRef.current, p, step)
			local v = if nextPageIndex then pageFramesRef.current[nextPageIndex] else nil
			if nextPageIndex and v and v.Parent then
				focusPage(v, selection) -- inferred equivalent call

				ref.current.scrollToIndex(nextPageIndex)
			end
		end

		local function pageFromSelection(step: number) -- 3 equivalent calls inferred from this helper
			local selection, v = getSelection() -- inferred equivalent call
			local pageIndex = findPageIndex(pageFramesRef.current, selection)
			if pageIndex == nil then
				return
			end
			local displayedPage, v2 = getDisplayedPage() -- inferred equivalent call
			pageFrom(if v2 then displayedPage else pageIndex, step, v)
		end

		ref2.current = pageFromSelection

		local v

		local instances = {
			[true] = GuiService.SelectedCoreObject,
			[false] = GuiService.SelectedObject,
		}
		local function onSelectionChanged(object, selection: boolean)
			local instance = instances[selection]
			instances[selection] = object
			local pageIndex = findPageIndex(pageFramesRef.current, object)
			if pageIndex == nil then
				return
			end
			local displayedPage, v = getDisplayedPage() -- inferred equivalent call
			local pageIndex2 = findPageIndex(pageFramesRef.current, instance)

			if pageIndex2 == pageIndex and pageIndex ~= displayedPage then
				return
			end
			if pageIndex2 == nil and v and pageIndex ~= displayedPage and isNavigationEnabled(selection) then -- inferred equivalent call
				focusPage(v, selection) -- inferred equivalent call
			else
				ref.current.scrollToIndex(pageIndex)
			end
		end

		local function bringFocusOnScreen(pageIndex: number, selection: boolean): boolean -- 2 equivalent calls inferred from this helper
			local displayedPage, v = getDisplayedPage() -- inferred equivalent call
			if v == nil or pageIndex == displayedPage then
				return false
			elseif isNavigationEnabled(selection) then -- inferred equivalent call
				focusPage(v, selection) -- inferred equivalent call
			end

			return true
		end
		local selectedObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
			onSelectionChanged(GuiService.SelectedObject, false)
		end)
		local selectedCoreObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedCoreObject")
			:Connect(function()
				onSelectionChanged(GuiService.SelectedCoreObject, true)
			end)

		local function onDirectionPressed(step: number, keyCode, inputType)
			local selection, v2 = getSelection() -- inferred equivalent call
			v = {
				step = step,
				keyCode = keyCode,
				inputType = inputType,
				lastSelection = selection,
				unmovedSince = os.clock(),
				isFirst = false,
			}
			local pageIndex = findPageIndex(pageFramesRef.current, selection)
			if pageIndex == nil then
				return
			elseif bringFocusOnScreen(pageIndex, v2) then -- inferred equivalent call
				return
			end
			if selection ~= lastSelection then
				return
			end
			RunService.Heartbeat:Once(function()
				if getSelection() == selection then -- inferred equivalent call
					pageFrom(pageIndex, step, v2)
				end
			end)
		end

		local heartbeatConnection = RunService.Heartbeat:Connect(function()
			local selection = getSelection() -- inferred equivalent call
			lastSelection = selection
			updateSelectablePages(selection)
			local v2 = v
			if v2 == nil then
				return
			end
			local result = advanceHeld(v2, selection, os.clock()) -- inferred equivalent call
			if v2.isReleased then
				if result or not v2.isFirst then
					v = nil
				end
				if result then
					pageFromSelection(v2.step) -- inferred equivalent call
				end
				return
			end
			if result then
				if not isStillHeld(v2, UserInputService) then
					v = nil
					return
				end
				pageFromSelection(v2.step) -- inferred equivalent call
			end
		end)

		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
			local pageStep = resolvePageStep(input.KeyCode)
			if pageStep == nil then
				return
			end
			if pageStep.onlyAtEdge then
				onDirectionPressed(pageStep.step, input.KeyCode, input.UserInputType)
			else
				pageFromSelection(pageStep.step) -- inferred equivalent call
			end
		end)

		local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
			if input.KeyCode ~= Enum.KeyCode.Thumbstick1 then
				return
			end
			local userInputType = input.UserInputType
			local y = input.Position.Y
			if math.abs(y) < 0.2 then
				dict[userInputType] = true
				thumbstickStepsByUserInputType[userInputType] = nil
			elseif dict[userInputType] ~= false then
				dict[userInputType] = false

				lastSelections[userInputType] = lastSelection
			end
			local thumbstickStep = resolveThumbstickStep(y) -- inferred equivalent call
			if
				thumbstickStep == nil
				and thumbstickStepsByUserInputType[userInputType] ~= nil
				and dict2[userInputType]
			then
				lastSelections[userInputType] = lastSelection
			end
			dict2[userInputType] = thumbstickStep ~= nil
			local v2 = v

			local isUserInputType = v2 ~= nil and v2.keyCode == nil and v2.inputType == userInputType
			if thumbstickStep == nil then
				if v2 and isUserInputType then
					if v2.isFirst then
						v2.isReleased = true
					else
						v = nil
					end
				end
			elseif v2 == nil or not isUserInputType or v2.step ~= thumbstickStep or v2.isReleased then
				local thumbstickStep2 = thumbstickStepsByUserInputType[userInputType]
				if thumbstickStep2 ~= nil and thumbstickStep2 ~= thumbstickStep then
					lastSelections[userInputType] = lastSelection
				end

				v = {
					step = thumbstickStep,
					keyCode = nil,
					inputType = userInputType,
					lastSelection = lastSelections[userInputType],
					unmovedSince = os.clock(), isFirst = true,
				}
				local selection, v3 = getSelection() -- inferred equivalent call
				local pageIndex = findPageIndex(pageFramesRef.current, selection)
				if pageIndex then
					bringFocusOnScreen(pageIndex, v3) -- inferred equivalent call
				end
			end
			if thumbstickStep ~= nil then
				thumbstickStepsByUserInputType[userInputType] = thumbstickStep
			end
		end)

		local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
			local v2 = v

			if v2 == nil or input.UserInputType ~= v2.inputType then
				return
			end
			if input.KeyCode == v2.keyCode then
				v = nil
			elseif v2.keyCode == nil and input.KeyCode == Enum.KeyCode.Thumbstick1 then
				if v2.isFirst then
					v2.isReleased = true
				else
					v = nil
				end
			end
		end)

		return function()
			selectedObjectChangedConnection:Disconnect()
			selectedCoreObjectChangedConnection:Disconnect()
			heartbeatConnection:Disconnect()
			inputBeganConnection:Disconnect()
			inputChangedConnection:Disconnect()
			inputEndedConnection:Disconnect()
			watch(nil) -- inferred equivalent call
			for k in stateSet do
				k.Selectable = false
				k.SelectionImageObject = nil
			end
			snappingFeedHiddenSelection:Destroy()
			ref2.current = nil
		end
	end, { pageFramesRef })

	return ReactFocusNavigation.useEventHandlerMap(result, current.scrollingFrameRef)
end

return {
	useSnappingFeedFocusPaging = useSnappingFeedFocusPaging,
	resolvePageStep = resolvePageStep,
	resolveThumbstickStep = resolveThumbstickStep,
	findNextPageIndex = findNextPageIndex,
	isStillHeld = isStillHeld,
	advanceHeld = advanceHeld,
}