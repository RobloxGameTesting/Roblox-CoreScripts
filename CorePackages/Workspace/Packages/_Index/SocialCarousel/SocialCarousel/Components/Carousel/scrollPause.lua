local function initialState()
	return { canvasX = nil, canvasY = nil, idleSeconds = 0, interacting = false }
end

local function isPointerHold(userInputType): boolean
	return userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch
end

local function pointerIsInside(vector: Vector2, vector_2: Vector2, vector_3: Vector2): boolean
	if vector_2.X <= 0 or vector_2.Y <= 0 then
		return false
	end
	return vector_3.X >= vector.X
		and vector_3.Y >= vector.Y
		and vector_3.X <= vector.X + vector_2.X
		and vector_3.Y <= vector.Y + vector_2.Y
end

local function advance(data, canvasX: number, p: number, flag: boolean?, canvasY: number?)
	local canvasY2 = if canvasY ~= nil then canvasY else data.canvasY
	if data.canvasX == nil then
		return {
			canvasX = canvasX,
			canvasY = canvasY2,
			idleSeconds = 0.15,
			interacting = false,
		}
	end

	local flag2 = canvasY ~= nil and canvasY ~= data.canvasY
	if canvasX ~= data.canvasX or flag2 then
		return {
			canvasX = canvasX,
			canvasY = canvasY2,
			idleSeconds = 0,
			interacting = true,
		}
	end

	if flag == true then
		return {
			canvasX = canvasX,
			canvasY = canvasY2,
			idleSeconds = data.idleSeconds + math.max(p, 0),
			interacting = true,
		}
	end

	if not data.interacting then
		return data
	end

	local idleSeconds = data.idleSeconds + math.max(p, 0)
	return {
		canvasX = canvasX,
		canvasY = canvasY2,
		idleSeconds = idleSeconds,
		interacting = idleSeconds < 0.15,
	}
end

return {
	SETTLE_SECONDS = 0.15,
	initialState = initialState,
	advance = advance,
	isPointerHold = isPointerHold,
	pointerIsInside = pointerIsInside,
}