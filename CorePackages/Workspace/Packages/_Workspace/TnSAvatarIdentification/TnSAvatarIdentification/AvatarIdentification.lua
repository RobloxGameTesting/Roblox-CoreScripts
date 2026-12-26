local TnSAvatarIdentification = script:FindFirstAncestor("TnSAvatarIdentification")

local GetFIntReportAnythingAvatarIdentificationCloseDiscardDistanceHundredths = require(TnSAvatarIdentification.Flags.GetFIntReportAnythingAvatarIdentificationCloseDiscardDistanceHundredths)

local GetFIntReportAnythingAvatarIdentificationDiscardFractionSkipThresholdPercent = require(TnSAvatarIdentification.Flags.GetFIntReportAnythingAvatarIdentificationDiscardFractionSkipThresholdPercent)

local GetFIntReportAnythingAvatarIdentificationOffScreenDiscardDistancePercent = require(TnSAvatarIdentification.Flags.GetFIntReportAnythingAvatarIdentificationOffScreenDiscardDistancePercent)
local Players = game:GetService("Players")

local parent = TnSAvatarIdentification.Parent
local SharedFlags = require(parent.SharedFlags)
local GetFFlagGetHumanoidDescriptionUpdatesV2E = SharedFlags.GetFFlagGetHumanoidDescriptionUpdatesV2E

local GetHumanoidDescription = require(parent.GetHumanoidDescription)

local IdentificationUtils = require(script.Parent.IdentificationUtils)

local v = GetFIntReportAnythingAvatarIdentificationCloseDiscardDistanceHundredths() / 100
local v2 = GetFIntReportAnythingAvatarIdentificationOffScreenDiscardDistancePercent() / 100
local v3 = GetFIntReportAnythingAvatarIdentificationDiscardFractionSkipThresholdPercent() / 100

local AvatarIdentification = {}

function getBBCorners(cframe: CFrame, size: Vector3)
	local positions = table.create(8)

	local xVector = cframe.XVector
	local yVector = cframe.YVector
	local zVector = cframe.ZVector
	local index = 1
	for i = -0.5, 0.5 do
		local product = xVector * i * size.X
		for j = -0.5, 0.5 do
			local product2 = yVector * j * size.Y
			for k = -0.5, 0.5 do
				local product3 = zVector * k * size.Z

				positions[index] = cframe.Position + product + product2 + product3
				index += 1
			end
		end
	end
	return positions
end

local v4 = v2 + 1
local v5 = -v2
local function fn(vector: Vector2): boolean -- 1 equivalent call inferred from this helper
	return vector.Y > v4 or vector.Y < v5 or vector.X > v4 or vector.X < v5
end

local v6 = {
	total = 0,
	offScreenDiscardCount = 0,
	tooCloseDiscardCount = 0,
	wasSkipped = false,
}

function getCoveringPolygon(list, currentCamera, viewportInfo)
	if #list == 0 then
		return {}, v6
	end

	local bbCorners = {}

	for _, item in ipairs(list) do
		local target = item.target

		local extentsCFrame = target.ExtentsCFrame
		local extentsSize = target.ExtentsSize
		local bbCorners2 = getBBCorners(extentsCFrame, extentsSize)
		for _, bbCorner in bbCorners2 do
			table.insert(bbCorners, bbCorner)
		end
	end

	local vectors = {}
	local tooCloseDiscardCount = 0
	local offScreenDiscardCount = 0
	assert(viewportInfo, "getCoveringPolygon requires viewportInfo")
	for _, bbCorner in ipairs(bbCorners) do
		local vector, v7 = IdentificationUtils.worldToFullViewportPointNormalized(bbCorner, currentCamera, viewportInfo)

		if v7 < v then
			tooCloseDiscardCount += 1
		elseif fn(vector) then -- inferred equivalent call
			offScreenDiscardCount += 1
		else
			vectors[#vectors + 1] = vector
		end
	end

	local state = {
		total = #bbCorners,
		offScreenDiscardCount = offScreenDiscardCount,
		tooCloseDiscardCount = tooCloseDiscardCount,
		wasSkipped = false,
	}

	if (tooCloseDiscardCount + offScreenDiscardCount) / #bbCorners > v3 then
		state.wasSkipped = true
		return {}, state
	end

	return getConvexHull(vectors), state
end

function getDistanceAlongCamLookVector(cframe: CFrame, currentCamera): number
	local currentCameraCFrame = currentCamera.CFrame

	local offset = cframe.Position - currentCameraCFrame.Position
	local dot = offset:Dot(currentCameraCFrame.LookVector)
	return dot
end

function getVisibleParts(currentCamera, player, filterDescendantsInstances)
	local position = currentCamera.CFrame.Position

	local character = player.Character
	if not character or not character.Parent then
		return 0, {}
	end

	local children = character:GetChildren()
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	raycastParams.IgnoreWater = true

	local count = 0
	local result = {}
	for _, part in ipairs(children) do
		if part:IsA("BasePart") then
			local cframe = part.CFrame
			local offset = cframe.Position - position

			count += 1
			local raycastResult = workspace:Raycast(position, offset, raycastParams)
			if raycastResult and raycastResult.Instance:IsDescendantOf(character) then
				table.insert(result, {
					result = raycastResult,
					target = part,
				})
			end
		end
	end

	return count, result
end

local function counterclockwise(vector: Vector2, vector_2: Vector2, vector2: Vector2) -- 1 equivalent call inferred from this helper
	return (vector_2 - vector):Cross(vector2 - vector_2)
end

function getConvexHull(vectors)
	if #vectors <= 2 then
		return {}
	end

	local vectors2 = {}
	local vector = vectors[1]
	local vectors3 = {}
	for i = 2, #vectors do
		local vector_2 = vectors[i]
		if vector_2.Y < vector.Y or vector_2.Y == vector.Y and vector_2.X < vector.X then
			vector = vector_2
		end
	end

	table.insert(vectors2, vector)
	local function angleFromLowest(vector2: Vector2): number -- 1 equivalent call inferred from this helper
		local vector_2 = vector2 - vector
		return math.atan2(vector_2.Y, vector_2.X)
	end

	for _, vector_2 in ipairs(vectors) do
		if vector_2 ~= vector then
			table.insert(vectors3, Vector3.new(vector_2.X, vector_2.Y, angleFromLowest(vector_2))) -- inferred equivalent call
		end
	end

	local function compareByAngle(a: Vector3, b: Vector3): boolean
		if a.Z ~= b.Z then
			return a.Z < b.Z
		end
		return (Vector2.new(a.X, a.Y) - vector).Magnitude < (Vector2.new(b.X, b.Y) - vector).Magnitude
	end

	table.sort(vectors3, compareByAngle)
	local vectors4 = {}

	local vector_2 = vectors3[1]

	for i = 2, #vectors3 do
		local vector_3 = vectors3[i]
		if vector_2.Z ~= vector_3.Z then
			table.insert(vectors4, Vector2.new(vector_2.X, vector_2.Y))
		end
		vector_2 = vector_3
	end
	table.insert(vectors4, Vector2.new(vector_2.X, vector_2.Y))

	if #vectors4 == 1 then
		return {}
	end

	table.insert(vectors2, vectors4[1])
	table.insert(vectors2, vectors4[2])
	for i = 3, #vectors4 do
		local vector_3 = vectors4[i]
		while #vectors2 > 1 and counterclockwise(vectors2[#vectors2 - 1], vectors2[#vectors2], vector_3) <= 0 do -- inferred equivalent call
			table.remove(vectors2)
		end
		table.insert(vectors2, vector_3)
	end
	return vectors2
end

function projectVertices(vectors, vector2: Vector2, vector2_2: Vector2)
	local minDot = math.huge
	local maxDot = -math.huge

	for _, vector in ipairs(vectors) do
		vector *= vector2_2
		local dot = vector:Dot(vector2)

		if dot < minDot then
			minDot = dot
		end

		if dot > maxDot then
			maxDot = dot
		end
	end

	return minDot, maxDot
end

function projectCircle(vector2: Vector2, p: number, vector2_2: Vector2)
	local unit = vector2_2.Unit
	local product = unit * p

	local vector = vector2 + product
	local vector_2 = vector2 - product

	local dot = vector:Dot(vector2_2)
	local dot2 = vector_2:Dot(vector2_2)

	if dot > dot2 then
		dot2, dot = dot, dot2
	end

	return dot, dot2
end

function getClosestPoint(vector: Vector2, convexHull, vector2: Vector2)
	local closestPoint = -1
	local minValue = math.huge
	for i, item in ipairs(convexHull) do
		item *= vector2
		local v = math.sqrt(math.pow(item.X - vector.X, 2) + math.pow(item.Y - vector.Y, 2))
		if v < minValue then
			minValue = v
			closestPoint = i
		end
	end
	return closestPoint
end

function intersectCirclePolygon(vector: Vector2, p: number, convexHull, vector2: Vector2): boolean
	for i, _ in ipairs(convexHull) do
		local product = convexHull[i] * vector2
		local product2 = convexHull[i % #convexHull + 1] * vector2
		local vector_2 = product2 - product

		local unit = Vector2.new(vector_2.Y, -vector_2.X).Unit
		local minValue, maxValue = projectVertices(convexHull, unit, vector2)
		local dot, dot2 = projectCircle(vector, p, unit)
		if minValue >= dot2 or maxValue <= dot then
			return false
		end
	end
	local closestPoint = getClosestPoint(vector, convexHull, vector2)

	if closestPoint == -1 then
		return false
	end

	local item = convexHull[closestPoint]
	local direction = (item - vector).Unit
	local minValue, maxValue = projectVertices(convexHull, direction, vector2)
	local dot, dot2 = projectCircle(vector, p, direction)

	if minValue >= dot2 or maxValue <= dot then
		return false
	end

	return true
end

function intersectCircleBox(vector: Vector2, p: number, vector_2: Vector2, vector_3: Vector2, _: Vector2): boolean
	local x = vector.X
	local y = vector.Y

	local v = x
	local v7 = y

	local x2 = vector_2.X
	local y2 = vector_2.Y

	local dx = vector_3.X - vector_2.X
	local dy = vector_3.Y - vector_2.Y

	if x < x2 then
		v = x2
	elseif x > x2 + dx then
		v = x2 + dx
	end

	if y < y2 then
		v7 = y2
	elseif y > y2 + dy then
		v7 = y2 + dy
	end

	local difference = x - v
	local difference2 = y - v7

	local length = math.sqrt(difference * difference + difference2 * difference2)

	return length <= p
end

function AvatarIdentification.getAvatarsForRegion(items, vector2: Vector2, p: number, p2: number, p3: number)
	local playersByUserId = {}

	local flag = p2 > p3

	local x = if flag then p2 / p3 else p3 / p2

	local vector2_2 = if flag then Vector2.new(x, 1) else Vector2.new(1, x)

	for _, item in pairs(items) do
		if not intersectCircleBox(
			vector2 * vector2_2,
			p * x,
			item.boundingBox.min * vector2_2,
			item.boundingBox.max * vector2_2,
			vector2_2
		) then
			continue
		end
		if #item.convexHull < 3 then
			continue
		elseif intersectCirclePolygon(vector2 * vector2_2, p * x, item.convexHull, vector2_2) then
			playersByUserId[item.player.UserId] = item.player
		end
	end

	return playersByUserId
end

function AvatarIdentification.getAvatarsForPoint(items, vector: Vector2)
	local playersByUserId = {}

	for _, item in pairs(items) do
		local boundingBox = item.boundingBox

		if
			vector.X < boundingBox.min.X
			or vector.Y < boundingBox.min.Y
			or vector.X > boundingBox.max.X
			or vector.Y > boundingBox.max.Y
		then
			continue
		end

		local convexHull = item.convexHull
		if #convexHull < 3 then
			continue
		end

		local lastValue = convexHull[#convexHull]
		local v = true
		local v7 = true
		for _, v8 in ipairs(convexHull) do
			local cross = (v8 - lastValue):Cross(vector - lastValue)

			v7 = v7 and cross <= 0
			v = v and cross >= 0
			lastValue = v8
		end

		if v or v7 then
			playersByUserId[item.player.UserId] = item.player
		end
	end

	return playersByUserId
end

function AvatarIdentification.getVisibleAvatars(flag: boolean?, value: number?)
	local players = Players:GetPlayers()
	local state = {
		totalPlayers = 0,
		checkedPlayers = 0,
		duration = 0,
	}

	local currentCamera = workspace.CurrentCamera
	if not currentCamera then
		return {}, state
	end

	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return {}, state
	end

	local character = localPlayer.Character

	local characters = {}
	local position

	if character then
		position = IdentificationUtils.getLocalCharacterPosition(character) or currentCamera.CFrame.Position
		local shouldIgnoreLocalCharacter = IdentificationUtils.shouldIgnoreLocalCharacter(character)
		if shouldIgnoreLocalCharacter then
			characters[#characters + 1] = character
		end
	else
		position = currentCamera.CFrame.Position
	end

	local viewportInfo = IdentificationUtils.getViewportInfo()
	state.viewportInfo = viewportInfo

	local result = {}
	local startTime = os.clock()
	state.totalPlayers = #players - 1

	local function fn2() -- 3 equivalent calls inferred from this helper
		state.duration = os.clock() - startTime
		return state
	end
	local function _(): boolean
		local duration = value or 0.5
		return os.clock() - startTime > duration
	end

	if position then
		table.sort(players, function(a, b): boolean
			local distanceFromCharacter = a:DistanceFromCharacter(position)
			local bDistanceFromCharacter = b:DistanceFromCharacter(position)
			return distanceFromCharacter < bDistanceFromCharacter
		end)
	end

	for _, player in ipairs(players) do
		if player == localPlayer and not flag then
			continue
		end
		if player.Character then
			if (value or 0.5) < os.clock() - startTime then
				return result, fn2() -- inferred equivalent call
			end

			local cframe, size = player.Character:GetBoundingBox()

			local distance = (cframe.Position - position).Magnitude

			local distanceAlongCamLookVector = getDistanceAlongCamLookVector(cframe, currentCamera)
			if not (distanceAlongCamLookVector < 0) then
				local bbCorners = getBBCorners(cframe, size)

				local viewportCorners, max = IdentificationUtils.getViewportCorners(
					bbCorners,
					currentCamera,
					viewportInfo
				)
				if max.X ~= 0 and max.Y ~= 0 then
					local visibleParts, list = getVisibleParts(currentCamera, player, characters)

					if (value or 0.5) < os.clock() - startTime then
						return result, fn2() -- inferred equivalent call
					end

					local hitRate = #list / visibleParts
					local coveringPolygon, pointProcessingStats = getCoveringPolygon(list, currentCamera, viewportInfo)

					local humanoidDescription, humanoidDescriptionStatus
					if GetFFlagGetHumanoidDescriptionUpdatesV2E() then
						humanoidDescription, humanoidDescriptionStatus = GetHumanoidDescription.getHumanoidDescription(player.UserId)
					end

					result[player.UserId] = {
						player = player,
						distance = distance,
						boundingBox = {
							min = viewportCorners,
							max = max,
						},
						hitRate = hitRate,
						convexHull = coveringPolygon,
						pointProcessingStats = pointProcessingStats,
						humanoidDescription = humanoidDescription,
						humanoidDescriptionStatus = humanoidDescriptionStatus,
					}
				end
			end

			state.checkedPlayers += 1
		end
	end

	return result, fn2() -- inferred equivalent call
end

return AvatarIdentification