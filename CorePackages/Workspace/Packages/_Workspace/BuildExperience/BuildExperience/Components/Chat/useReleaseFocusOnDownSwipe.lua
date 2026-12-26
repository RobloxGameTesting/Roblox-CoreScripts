local UserInputService = game:GetService("UserInputService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local useChatSessionCore = require(BuildExperience.Chat.useChatSessionCore)

local function getInputPosition(current): Vector2 -- 2 equivalent calls inferred from this helper
	return Vector2.new(current.Position.X, current.Position.Y)
end

local function isPositionHorizontallyInsideGuiObject(inputPosition: Vector2, current): boolean -- 1 equivalent call inferred from this helper
	local dx = inputPosition.X - current.AbsolutePosition.X
	return dx >= 0 and dx <= current.AbsoluteSize.X
end

local function isDownSwipe(vector: Vector2): boolean -- 1 equivalent call inferred from this helper
	return vector.Y >= 24 and vector.Y > math.abs(vector.X)
end

local function didDownSwipeCrossGuiObject(current: Vector2, inputPosition: Vector2, current2): boolean
	if not isDownSwipe(inputPosition - current) then -- inferred equivalent call
		return false
	end

	local x = current2.AbsolutePosition.X
	local x2 = x + current2.AbsoluteSize.X
	local min = math.min(current.X, inputPosition.X)
	local max = math.max(current.X, inputPosition.X)
	local y = current2.AbsolutePosition.Y
	local y2 = y + current2.AbsoluteSize.Y

	return x <= max and x2 >= min and y2 >= current.Y and y <= inputPosition.Y
end

local function useReleaseFocusOnDownSwipe(p, p2)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)

	local callback = React.useCallback(function()
		if ref3.current then
			ref3.current:Disconnect()
			ref3.current = nil
		end
		ref.current = nil
		ref2.current = nil
	end, {})

	local callback2 = React.useCallback(function()
		local current = if p2 then p2.current else nil
		if current then
			current.releaseFocus()
		end
	end, { p2 })

	React.useEffect(function()
		local function maybeReleaseFocus(current): boolean -- 2 equivalent calls inferred from this helper
			local refCurrent = ref2.current
			if ref.current ~= current or refCurrent == nil then
				return false
			end

			local current2 = p.current
			local inputPosition = getInputPosition(current) -- inferred equivalent call
			if current2 ~= nil and didDownSwipeCrossGuiObject(refCurrent, inputPosition, current2) then
				callback()
				callback2()
				return true
			end

			return false
		end

		local function handleInputChanged(current) -- 1 equivalent call inferred from this helper
			if maybeReleaseFocus(current) then -- inferred equivalent call
				return
			end
			if
				current.UserInputState == Enum.UserInputState.End
				or current.UserInputState == Enum.UserInputState.Cancel
			then
				callback()
			end
		end

		local touchStartedConnection = UserInputService.TouchStarted:Connect(function(current)
			callback()

			local current2 = p.current
			local current3 = if p2 then p2.current else nil
			if current2 == nil or current3 == nil then
				return
			end
			local inputPosition = getInputPosition(current) -- inferred equivalent call
			if
				not isPositionHorizontallyInsideGuiObject(inputPosition, current2) -- inferred equivalent call
				or inputPosition.Y > current2.AbsolutePosition.Y + current2.AbsoluteSize.Y
			then
				return
			end

			ref.current = current
			ref2.current = inputPosition
			ref3.current = current.Changed:Connect(function()
				handleInputChanged(current) -- inferred equivalent call
			end)
		end)

		local touchEndedConnection = UserInputService.TouchEnded:Connect(function(otherPart)
			if ref.current == otherPart and not maybeReleaseFocus(otherPart) then -- inferred equivalent call
				callback()
			end
		end)

		return function()
			touchStartedConnection:Disconnect()
			touchEndedConnection:Disconnect()
			callback()
		end
	end, { p, p2, callback, callback2 })
end

return useReleaseFocusOnDownSwipe