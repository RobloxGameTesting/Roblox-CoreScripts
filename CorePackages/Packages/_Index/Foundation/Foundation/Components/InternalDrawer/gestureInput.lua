local Foundation = script:FindFirstAncestor("Foundation")

local Connection = require(Foundation.Utility.Wrappers.Connection)
local DragIntent = require(Foundation.Enums.DragIntent)
local Services = require(Foundation.Utility.Wrappers.Services)
local Signal = require(Foundation.Utility.Wrappers.Signal)
local swipeMath = require(script.Parent.swipeMath)

local UserInputService = Services.UserInputService

local function isInside(guiObject, vector: Vector3): boolean
	local absolutePosition = guiObject.AbsolutePosition
	local absoluteSize = guiObject.AbsoluteSize
	return vector.X >= absolutePosition.X
		and vector.Y >= absolutePosition.Y
		and vector.X <= absolutePosition.X + absoluteSize.X
		and vector.Y <= absolutePosition.Y + absoluteSize.Y
end

local function isPointerDown(input): boolean -- 1 equivalent call inferred from this helper
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function matchesMove(a, b): boolean
	if b.UserInputType == Enum.UserInputType.Touch then
		return a == b
	end
	return a.UserInputType == Enum.UserInputType.MouseMovement
end

local function matchesRelease(a, b): boolean
	if b.UserInputType == Enum.UserInputType.Touch then
		return a == b
	end
	return a.UserInputType == Enum.UserInputType.MouseButton1
end

local function canBegin(p, p2)
	return p == nil and isPointerDown(p2) and UserInputService:GetFocusedTextBox() == nil -- inferred equivalent call
end

local function beginGesture(input, lastTime: number)
	return {
		input = input,
		startX = input.Position.X,
		startY = input.Position.Y,
		lastX = input.Position.X,
		lastTime = lastTime,
		velocityX = 0,
		intent = DragIntent.Pending,
		lastProgress = nil,
	}
end

local function updateClaim(data, p: number, y: number, p2: number?): boolean -- 1 equivalent call inferred from this helper
	if data.intent ~= DragIntent.Pending then
		return false
	end

	local classifyDrag = swipeMath.classifyDrag(p, y, 8, p2)
	if classifyDrag == DragIntent.Claim then
		data.intent = DragIntent.Claim
		return true
	end
	if classifyDrag == DragIntent.Ignore then
		data.intent = DragIntent.Ignore
	end
	return false
end

local function sampleVelocity(state, lastX: number, lastTime: number) -- 1 equivalent call inferred from this helper
	local difference = lastTime - state.lastTime
	if difference > 0 then
		state.velocityX = (lastX - state.lastX) / difference
	end
	state.lastX = lastX
	state.lastTime = lastTime
end

local function move(data, p, p2: number?)
	local position = p.Position
	local x = position.X
	local difference = x - data.startX
	local y = position.Y - data.startY
	local result = updateClaim(data, difference, y, p2) -- inferred equivalent call

	local isClaim = data.intent == DragIntent.Claim
	if isClaim then
		sampleVelocity(data, x, os.clock()) -- inferred equivalent call
	end
	return result, isClaim, x
end

local function setProgressIfChanged(p, callback, lastProgress: number)
	if p.lastProgress == lastProgress then
		return
	end
	p.lastProgress = lastProgress
	callback(lastProgress)
end

local function isOwnHit(ancestor, instance, ancestor2): boolean -- 2 equivalent calls inferred from this helper
	if instance == ancestor or instance:IsDescendantOf(ancestor) then
		return true
	end
	return ancestor2 ~= nil and (instance == ancestor2 or instance:IsDescendantOf(ancestor2))
end

local function topGuiAt(instance, vector: Vector3, ancestor)
	local gui = instance:FindFirstAncestorWhichIsA("PlayerGui")
	if gui == nil then
		gui = instance:FindFirstAncestorWhichIsA("CoreGui")
	end
	if gui == nil then
		return nil
	end
	for _, guiObject in gui:GetGuiObjectsAtPosition(vector.X, vector.Y) do
		if
			typeof(guiObject) == "Instance"
			and guiObject:IsA("GuiObject")
			and (guiObject.Active or isOwnHit(instance, guiObject, ancestor)) -- inferred equivalent call
		then
			return guiObject
		end
	end
	return nil
end

local function isForeignHit(ancestor, instance, ancestor2): boolean
	if instance == nil then
		return false
	end
	return not isOwnHit(ancestor, instance, ancestor2) -- inferred equivalent call
end

local function connectPointer(data)
	local result

	local function stopTracking() -- 2 equivalent calls inferred from this helper
		if result ~= nil then
			Connection.Disconnect(result)
			result = nil
		end
	end

	local result2 = Signal.Connect(UserInputService.InputBegan, function(input)
		if data.onBegan(input) and result == nil then
			result = Signal.Connect(UserInputService.InputChanged, data.onChanged)
		end
	end)
	local result3 = Signal.Connect(UserInputService.InputEnded, function(input)
		if data.onEnded(input) then
			stopTracking() -- inferred equivalent call
		end
	end)

	return function()
		Connection.Disconnect(result2)
		Connection.Disconnect(result3)
		stopTracking() -- inferred equivalent call
	end
end

return {
	beginGesture = beginGesture,
	canBegin = canBegin,
	connectPointer = connectPointer,
	isForeignHit = isForeignHit,
	isInside = isInside,
	matchesMove = matchesMove,
	matchesRelease = matchesRelease,
	move = move,
	sampleVelocity = sampleVelocity,
	setProgressIfChanged = setProgressIfChanged,
	topGuiAt = topGuiAt,
	updateClaim = updateClaim,
}