local parent = script.Parent.Parent

local VirtualCursorModular = script:FindFirstAncestor("VirtualCursorModular")
local parent2 = VirtualCursorModular.Parent
local SharedFlags = require(parent2.SharedFlags)
local FFlagEnableVirtualCursorDebugging = SharedFlags.FFlagEnableVirtualCursorDebugging
local FFlagVirtualCursorMoveAssistIntentRamp = SharedFlags.FFlagVirtualCursorMoveAssistIntentRamp

local Properties = require(parent.Properties)

local MoveAssistMinInputMagnitude = Properties.MoveAssistMinInputMagnitude

local halfCursorRadius = Properties.CursorRadius * 0.5

local function normalizeSafe(vector2: Vector2): Vector2 -- 4 equivalent calls inferred from this helper
	local magnitude = vector2.Magnitude
	if magnitude > 0.00001 then
		return vector2 / magnitude
	end
	return Vector2.zero
end

local function closestPointOnRect(vector: Vector2, vector_2: Vector2, vector_3: Vector2): Vector2 -- 2 equivalent calls inferred from this helper
	local x = vector_2.X
	local y = vector_2.Y
	local max = vector_2.X + vector_3.X
	local max2 = vector_2.Y + vector_3.Y

	return Vector2.new(math.clamp(vector.X, x, max), math.clamp(vector.Y, y, max2))
end

local function smoothStep(dt: number): number -- 1 equivalent call inferred from this helper
	return dt * dt * (3 - dt * 2)
end

local function computeAimPoint(candidate, cursorPosition: Vector2, cursorRadius: number, y: number)
	local absoluteSize = candidate.AbsoluteSize
	local absolutePosition = candidate.AbsolutePosition
	local vector = absolutePosition - Vector2.new(cursorRadius, cursorRadius)
	local vector_2 = absoluteSize + Vector2.new(y, y)
	local result = closestPointOnRect(cursorPosition, vector, vector_2) -- inferred equivalent call

	local position = absolutePosition + absoluteSize / 2

	local ratio = math.max(absoluteSize.X, absoluteSize.Y) / y
	local alpha = math.clamp(1 - ratio / 0.5, 0, 1)

	local lerped = result:Lerp(position, alpha)
	local lerped2: Vector2 = closestPointOnRect(cursorPosition, absolutePosition, absoluteSize):Lerp(position, alpha) -- inferred equivalent call
	return lerped, lerped2
end

local function scoreCandidate(candidate, cursorPosition: Vector2, vector: Vector2, cursorRadius: number, p: number)
	local absoluteSize = candidate.AbsoluteSize
	local sum = absoluteSize.X * math.abs(vector.Y) + absoluteSize.Y * math.abs(vector.X)
	local ratio = sum / p
	if ratio >= 1 then
		return nil
	end

	local remaining = math.clamp(1 - ratio ^ 2, 0, 1)
	local aimPoint, aimPoint2 = computeAimPoint(candidate, cursorPosition, cursorRadius, p)

	local difference = aimPoint - cursorPosition
	local magnitude = difference.Magnitude
	local safe = normalizeSafe(difference) -- inferred equivalent call
	local dot = vector:Dot(safe)

	local scored = magnitude < Properties.MoveAssistRadius and dot > 0.25
	local influence = 0
	if scored then
		local remaining2 = math.clamp(1 - magnitude / Properties.MoveAssistRadius, 0, 1)
		influence = smoothStep(remaining2) * dot * remaining -- inferred equivalent call
	end

	return {
		scored = scored,
		influence = influence,
		dirToButton = safe,
		distance = magnitude,
		dot = dot,
		aimPoint = aimPoint2,
	}
end

local function computeAssistStrength(
	bestInfluence: number,
	p: number,
	dot: number,
	distance: number,
	flag: boolean,
	strengthMultiplier: number,
	intentFactor: number
)
	local confidence = if bestInfluence > 0 then (bestInfluence - p) / bestInfluence else 0
	local v = if flag then 0.08 else 0.15
	local confidenceStrength = math.clamp((confidence - v) / (0.4 - v), 0, 1)

	local inputFollowStrength = math.clamp((dot - 0.25) / 0.75, 0, 1)

	local arrivalFactor = math.clamp(distance / halfCursorRadius, 0, 1)

	local assistStrength = math.clamp(
		strengthMultiplier * intentFactor * confidenceStrength * inputFollowStrength * arrivalFactor,
		0,
		1
	)

	return {
		assistStrength = assistStrength,
		confidence = confidence,
		confidenceStrength = confidenceStrength,
		inputFollowStrength = inputFollowStrength,
		arrivalFactor = arrivalFactor,
	}
end

local MoveAssistController = {}
MoveAssistController.__index = MoveAssistController

function MoveAssistController.new()
	local self = setmetatable({
		_assistTarget = nil,
		_debugSnapshot = nil,
	}, MoveAssistController)

	if FFlagEnableVirtualCursorDebugging then
		print("[VirtualCursor] MoveAssistController created")
	end

	return self
end

function MoveAssistController:applyMoveAssist(vector2: Vector2, data)
	local cursorPosition = data.cursorPosition
	local candidates = data.candidates
	local strengthMultiplier = math.clamp(data.strengthMultiplier, 0, 1)

	local list
	if FFlagEnableVirtualCursorDebugging then
		local candidates2 = {}
		list = candidates2
		self._debugSnapshot = {
			active = false,
			cursorPosition = cursorPosition,
			radius = Properties.MoveAssistRadius,
			inputDir = normalizeSafe(vector2), -- inferred equivalent call
			finalDir = normalizeSafe(vector2), -- inferred equivalent call
			inputMagnitude = vector2.Magnitude,
			candidates = candidates2,
			committed = nil,
			masterGain = strengthMultiplier,
			intentFactor = 0,
			confidence = 0,
			confidenceStrength = 0,
			inputFollowStrength = 0,
			arrivalFactor = 0,
			assistStrength = 0,
			bestInfluence = 0,
		}
	end

	if strengthMultiplier <= 0 or not candidates or #candidates == 0 then
		self._assistTarget = nil
		return vector2
	end

	local magnitude = vector2.Magnitude
	if magnitude < 0.00001 then
		self._assistTarget = nil
		return Vector2.zero
	end

	local intentFactor

	if FFlagVirtualCursorMoveAssistIntentRamp then
		intentFactor = math.clamp((magnitude - MoveAssistMinInputMagnitude) / (0.7 - MoveAssistMinInputMagnitude), 0, 1)
		if intentFactor <= 0 then
			self._assistTarget = nil
			return vector2
		end
	else
		if magnitude < MoveAssistMinInputMagnitude then
			self._assistTarget = nil
			return vector2
		end
		intentFactor = 1
	end

	local cursorRadius = Properties.CursorRadius
	local scaledCursorRadius = cursorRadius * 2
	local vector = vector2 / magnitude

	local bestInfluence, v = 0, 0
	local dirToButton = Vector2.zero
	local distance = 0
	local dot = 0
	local foundCandidate
	local v2
	for _, candidate in candidates do
		local v3
		if list then
			local v4 = {
				position = candidate.AbsolutePosition,
				size = candidate.AbsoluteSize,
				influence = 0,
				aimPoint = nil,
				state = "skipped",
			}
			v3 = v4
			table.insert(list, v4)
		end

		local scoreCandidate2 = scoreCandidate(candidate, cursorPosition, vector, cursorRadius, scaledCursorRadius)
		if scoreCandidate2 then
			if v3 then
				v3.aimPoint = scoreCandidate2.aimPoint
				if scoreCandidate2.scored then
					v3.influence = scoreCandidate2.influence
					v3.state = "scored"
				end
			end

			if scoreCandidate2.scored then
				local influence = scoreCandidate2.influence
				if self._assistTarget ~= nil and candidate == self._assistTarget then
					influence *= 1.25
				end

				if influence > bestInfluence then
					v = bestInfluence
					bestInfluence = influence
					dirToButton = scoreCandidate2.dirToButton
					distance = scoreCandidate2.distance
					dot = scoreCandidate2.dot
					foundCandidate = candidate
					v2 = v3
				elseif influence > v then
					v = influence
				end
			end
		end
	end

	if not foundCandidate or bestInfluence < 0.05 then
		self._assistTarget = nil
		return vector2
	end

	local flag = false
	if self._assistTarget then
		flag = foundCandidate == self._assistTarget
	end

	local v3 = if flag then 0.25 else 0.5
	if dot < v3 then
		self._assistTarget = nil
		return vector2
	end

	local assistStrength = computeAssistStrength(
		bestInfluence,
		v,
		dot,
		distance,
		flag,
		strengthMultiplier,
		intentFactor
	)
	if assistStrength.assistStrength <= 0 then
		self._assistTarget = nil
		return vector2
	end

	self._assistTarget = foundCandidate

	local safe = normalizeSafe(vector:Lerp(dirToButton, assistStrength.assistStrength)) -- inferred equivalent call
	if safe == Vector2.zero then
		return vector2
	end

	local product = safe * magnitude
	if FFlagEnableVirtualCursorDebugging then
		if (product - vector2).Magnitude > 0 then
			print("Move input adjusted from", vector2, "to", product)
		end
		local debugSnapshot = self._debugSnapshot
		if debugSnapshot then
			debugSnapshot.active = true
			debugSnapshot.finalDir = safe
			debugSnapshot.intentFactor = intentFactor
			debugSnapshot.confidence = assistStrength.confidence
			debugSnapshot.confidenceStrength = assistStrength.confidenceStrength
			debugSnapshot.inputFollowStrength = assistStrength.inputFollowStrength
			debugSnapshot.arrivalFactor = assistStrength.arrivalFactor
			debugSnapshot.assistStrength = assistStrength.assistStrength
			debugSnapshot.bestInfluence = bestInfluence
			debugSnapshot.committed = foundCandidate
		end
		if v2 then
			v2.state = "committed"
		end
	end
	return product
end

function MoveAssistController:clearDebugSnapshot()
	self._debugSnapshot = nil
end

return MoveAssistController