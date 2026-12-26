local CoreGui = game:GetService("CoreGui")
local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local useChatIsVisible = require(script.Parent.useChatIsVisible)
local LuauPolyfill = require(parent.LuauPolyfill)
local setTimeout = LuauPolyfill.setTimeout
local getGuiObjectBackgroundTransparency = require(AppChat.Utils.getGuiObjectBackgroundTransparency)
local FFlagAppChatGuiVisibleUsesStyledTransparency = require(AppChat.Flags.FFlagAppChatGuiVisibleUsesStyledTransparency)

local defineFastInt = game:DefineFastInt("AppChat.GuiVisibleBatchUpdateIntervalMs", 1000)

local function getGuiObjectIsObscuredAtPosition(ancestor, x: number, y: number): boolean
	local guiObjectsAtPosition = CoreGui:GetGuiObjectsAtPosition(x, y)
	for _, guiObject in guiObjectsAtPosition do
		if not guiObject:IsA("GuiObject") then
			continue
		end

		local backgroundTransparency
		if FFlagAppChatGuiVisibleUsesStyledTransparency then
			backgroundTransparency = getGuiObjectBackgroundTransparency(guiObject)
		else
			backgroundTransparency = guiObject.BackgroundTransparency
		end
		if guiObject == ancestor then
			return false
		elseif
			guiObject.Visible ~= false
			and not (backgroundTransparency > 0.95)
			and not guiObject:IsDescendantOf(ancestor)
		then
			return true
		end
	end
	return false
end

local function getGuiObjectIsObscured(current)
	local absolutePosition = current.AbsolutePosition
	local absoluteSize = current.AbsoluteSize
	local position = absolutePosition + absoluteSize * 0.5

	local position2 = absolutePosition + absoluteSize
	local position3 = absolutePosition + Vector2.new(absoluteSize.X, 0)
	local position4 = absolutePosition + Vector2.new(0, absoluteSize.Y)
	local v = 1

	local uiCorner = current:FindFirstChildOfClass("UICorner")
	if uiCorner and uiCorner:IsA("UICorner") then
		local offset = uiCorner.CornerRadius.Offset

		if offset > 0 then
			v = math.ceil(offset * 0.3) + 1
		end
	end

	local guiObjectIsObscuredAtPosition = getGuiObjectIsObscuredAtPosition(current, position.X, position.Y)

	local guiObjectIsObscuredAtPosition2 = getGuiObjectIsObscuredAtPosition(
		current,
		absolutePosition.X + v,
		absolutePosition.Y + v
	)

	local guiObjectIsObscuredAtPosition3 = getGuiObjectIsObscuredAtPosition(current, position4.X + v, position4.Y - v)

	local guiObjectIsObscuredAtPosition4 = getGuiObjectIsObscuredAtPosition(current, position3.X - v, position3.Y + v)

	local guiObjectIsObscuredAtPosition5 = getGuiObjectIsObscuredAtPosition(current, position2.X - v, position2.Y - v)

	return guiObjectIsObscuredAtPosition
		or guiObjectIsObscuredAtPosition2
		or guiObjectIsObscuredAtPosition3
		or guiObjectIsObscuredAtPosition4
		or guiObjectIsObscuredAtPosition5
end

local function useIsGuiInChatVisible(p, p2)
	local chatIsVisible = useChatIsVisible()
	local state, setState = React.useState(false)
	local ref = React.useRef(nil)

	React.useEffect(function()
		local function updateIsGuiVisible() -- 1 equivalent call inferred from this helper
			if p.current and p.current:IsA("GuiObject") then
				local isNotOccluded = p.current.IsNotOccluded
				local guiObjectIsObscured = getGuiObjectIsObscured(p.current)
				setState(isNotOccluded and not guiObjectIsObscured)
			else
				setState(false)
			end
		end
		local function queueUpdateIsGuiVisible() -- 2 equivalent calls inferred from this helper
			if ref.current then
				return
			end
			ref.current = setTimeout(function()
				ref.current = nil
				updateIsGuiVisible() -- inferred equivalent call
			end, defineFastInt)
		end
		local function onDescendantEvent(guiObject)
			if not guiObject:IsA("GuiObject") then
				return
			end
			queueUpdateIsGuiVisible() -- inferred equivalent call
		end
		queueUpdateIsGuiVisible() -- inferred equivalent call

		local connections = {}
		if p.current and p.current:IsA("GuiObject") and chatIsVisible then
			table.insert(
				connections,
				p.current:GetPropertyChangedSignal("IsNotOccluded"):Connect(queueUpdateIsGuiVisible)
			)

			local layerCollector = p.current:FindFirstAncestorWhichIsA("LayerCollector")
			if layerCollector then
				table.insert(connections, layerCollector.DescendantAdded:Connect(onDescendantEvent))
				table.insert(connections, layerCollector.DescendantRemoving:Connect(onDescendantEvent))
			end
		end

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, Cryo.List.join(p2, { chatIsVisible }))

	return chatIsVisible and state
end
return useIsGuiInChatVisible