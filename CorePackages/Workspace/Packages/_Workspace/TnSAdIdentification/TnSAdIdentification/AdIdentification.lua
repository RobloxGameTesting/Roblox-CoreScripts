local AdService = game:GetService("AdService")
local Players = game:GetService("Players")

local TnSAdIdentification = script:FindFirstAncestor("TnSAdIdentification")

local GetFIntAdIdentificationMinimumAreaPerMyriad = require(TnSAdIdentification.Flags.GetFIntAdIdentificationMinimumAreaPerMyriad)

local GetFIntAdIdentifiedTelemetryThrottleHundredthsPercent = require(TnSAdIdentification.Flags.GetFIntAdIdentifiedTelemetryThrottleHundredthsPercent)

local parent = TnSAdIdentification.Parent
local LoggingProtocol = require(parent.LoggingProtocol)
local default = LoggingProtocol.default

local AvatarIdentification = require(parent.AvatarIdentification)
local IdentificationUtils = AvatarIdentification.IdentificationUtils

local clamped = math.max(GetFIntAdIdentificationMinimumAreaPerMyriad() / 10000, 0)

local AdIdentification = {}

function getLocalCharacterPosition(character)
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then
		return nil
	end
	return humanoidRootPart.Position
end

function checkVisibility(currentCamera, basePart, assetCorners, filterDescendantsInstances)
	local position = currentCamera.CFrame.Position
	local viewportSize = currentCamera.ViewportSize

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	raycastParams.IgnoreWater = true

	local count = 0
	local count2 = 0

	local assetCornerDifference = assetCorners[2] - assetCorners[1]
	local assetCornerDifference2 = assetCorners[3] - assetCorners[1]

	for i = 1, 4 do
		local v = assetCornerDifference * (i - 0.5) / 4
		for j = 1, 4 do
			local worldPoint = assetCorners[1] + v + assetCornerDifference2 * (j - 0.5) / 4
			local difference = worldPoint - position

			count += 1

			local viewportPoint = currentCamera:WorldToViewportPoint(worldPoint)

			if
				viewportPoint.Z < 0
				or viewportPoint.X < 0
				or viewportPoint.Y < 0
				or viewportPoint.X > viewportSize.X
				or viewportPoint.Y > viewportSize.Y
			then
				continue
			end

			local raycastResult = workspace:Raycast(position, difference * 1.1, raycastParams)

			if raycastResult and raycastResult.Instance == basePart then
				count2 += 1
			end
		end
	end

	return count2 / count
end

function createSingleVisibleRegionFromWorldSpaceCorners(assetCorners, currentCamera, viewportInfo)
	local vectors = table.create(#assetCorners)
	for i, assetCorner in ipairs(assetCorners) do
		local worldToFullViewportPointNormalized = IdentificationUtils.worldToFullViewportPointNormalized(
			assetCorner,
			currentCamera,
			viewportInfo
		)
		vectors[i] = Vector2.new(worldToFullViewportPointNormalized.X, worldToFullViewportPointNormalized.Y)
	end

	return { convexHull = { vectors[1], vectors[2], vectors[4], vectors[3] }, id = 1 }
end

function getAdCenterAndScreenArea(assetCorners, currentCamera)
	local viewportSize = currentCamera.ViewportSize
	local vector3 = Vector3.zero
	local v = 0
	local list = {}

	for _, worldPoint in ipairs(assetCorners) do
		vector3 += worldPoint
		local viewportPoint = currentCamera:WorldToViewportPoint(worldPoint)
		table.insert(list, Vector2.new(viewportPoint.X, viewportPoint.Y) / viewportSize)
	end

	vector3 /= 4

	v += math.abs((list[2] - list[1]):Cross(list[3] - list[1]))

	v += math.abs((list[2] - list[4]):Cross(list[3] - list[4]))

	v /= 2

	return vector3, v
end

function AdIdentification.getAdsForPoint(items, vector: Vector2)
	local ads = {}
	for k, ad in pairs(items) do
		local boundingBox = ad.boundingBox

		if
			vector.X < boundingBox.min.X
			or vector.Y < boundingBox.min.Y
			or vector.X > boundingBox.max.X
			or vector.Y > boundingBox.max.Y
		then
			continue
		end
		for _, visibleRegion in ipairs(ad.visibleRegions) do
			local convexHull = visibleRegion.convexHull
			if #convexHull < 3 then
				continue
			end

			local lastValue = convexHull[#convexHull]
			local v = true
			local v2 = true
			for _, v3 in ipairs(convexHull) do
				local cross = (v3 - lastValue):Cross(vector - lastValue)

				v2 = v2 and cross <= 0
				v = v and cross >= 0
				lastValue = v3
			end
			if v or v2 then
				ads[k] = ad
				break
			end
		end
	end
	return ads
end

function AdIdentification.getVisibleAds()
	local result = {}
	local state = {
		totalAds = 0,
		checkedAds = 0,
		duration = 0,
	}

	local reportAdInfo = AdService:GetReportAdInfo()

	local currentCamera = workspace.CurrentCamera
	if not currentCamera then
		return result, state
	end

	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return result, state
	end

	local character = localPlayer.Character

	local filterDescendantsInstances = {}

	local position
	if character then
		position = getLocalCharacterPosition(character) or currentCamera.CFrame.Position
	else
		position = currentCamera.CFrame.Position
	end

	local viewportInfo = IdentificationUtils.getViewportInfo()
	state.viewportInfo = viewportInfo

	local startTime = os.clock()
	state.totalAds = #reportAdInfo

	local function fn() -- 3 equivalent calls inferred from this helper
		state.duration = os.clock() - startTime
		return state
	end

	local function fn2(): boolean -- 2 equivalent calls inferred from this helper
		return os.clock() - startTime > 0.2
	end
	local i = 1
	for _, v in ipairs(reportAdInfo) do
		if fn2() then -- inferred equivalent call
			return result, fn() -- inferred equivalent call
		end

		local basePart = v.basePart
		local adUnitName = v.adUnitName
		local assetId = v.assetId
		local encryptedAdTrackingData = v.encryptedAdTrackingData
		local encryptionMetadata = v.encryptionMetadata

		if encryptedAdTrackingData == "" or encryptionMetadata == "" or assetId == "11307989327" then
			state.checkedAds += 1
		else
			local assetCorners = v.assetCorners
			if not assetCorners or #assetCorners < 4 then
				state.checkedAds += 1
			else
				local adCenterAndScreenArea, v2 = getAdCenterAndScreenArea(assetCorners, currentCamera)

				local distance = (adCenterAndScreenArea - position).Magnitude

				local dot = (adCenterAndScreenArea - currentCamera.CFrame.Position):Dot(currentCamera.CFrame.LookVector)
				if dot < 0 then
					state.checkedAds += 1
				else
					local unit = (assetCorners[1] - assetCorners[2]):Cross(
						assetCorners[1] - assetCorners[3]
					).Unit

					local difference = adCenterAndScreenArea - basePart.Position
					if unit:Dot(difference) < 0 then
						unit = -unit
					end

					local dot2 = (currentCamera.CFrame.Position - adCenterAndScreenArea):Dot(unit)
					if dot2 < 0 then
						state.checkedAds += 1
					else
						local viewportCorners, max = IdentificationUtils.getViewportCorners(
							assetCorners,
							currentCamera,
							viewportInfo
						)

						if viewportCorners == IdentificationUtils.defaultMin or v2 < clamped then
							state.checkedAds += 1
						else
							local hitRate = checkVisibility(
								currentCamera,
								basePart,
								assetCorners,
								filterDescendantsInstances
							)
							if hitRate < 0.3 then
								state.checkedAds += 1
							else
								if fn2() then -- inferred equivalent call
									return result, fn() -- inferred equivalent call
								end

								result[i] = {
									distance = distance,
									boundingBox = {
										min = viewportCorners,
										max = max,
									},
									hitRate = hitRate,
									visibleRegions = { createSingleVisibleRegionFromWorldSpaceCorners(
											assetCorners,
											currentCamera,
											viewportInfo
										) },
									adUnitName = adUnitName,
									assetId = assetId,
									encryptedAdTrackingData = encryptedAdTrackingData,
									encryptionMetadata = encryptionMetadata,
								}

								default:logRobloxTelemetryEvent(
									{
										eventName = "AdIdentifiedInAbuseReport",
										backends = { LoggingProtocol.TelemetryBackends.Points },
										throttlingPercentage = GetFIntAdIdentifiedTelemetryThrottleHundredthsPercent(),
										lastUpdated = { 24, 6, 25 },
										description = "Ad Identified in Report Anything Screenshot",
									},
									nil,
									{
										assetId = assetId,
										encryptedAdTrackingData = encryptedAdTrackingData,
										encryptionMetadata = encryptionMetadata,
									}
								)

								state.checkedAds += 1
								i += 1
							end
						end
					end
				end
			end
		end
	end

	return result, fn() -- inferred equivalent call
end

return AdIdentification