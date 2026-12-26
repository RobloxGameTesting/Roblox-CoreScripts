local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local DefaultBodyColorRanges = require(AvatarWorkshop.Constants.DefaultBodyColorRanges)

local SkinColorSliderUtils = {}

local currentBodyColorRanges

local function getDistanceAndScaleBetweenColors(color: Color3, color2: Color3, color3: Color3): (number, number)
	local vector3 = Vector3.new(color.R, color.G, color.B)
	local vector3_2 = Vector3.new(color2.R, color2.G, color2.B)
	local vector3_3 = Vector3.new(color3.R, color3.G, color3.B)

	local vector = vector3_2 - vector3
	local vector_2 = vector3_3 - vector3

	if vector_2:Dot(vector) <= 0 then
		return vector_2.Magnitude, 0
	end

	local vector_3 = vector3_3 - vector3_2
	if vector_3:Dot(vector) >= 0 then
		return vector_3.Magnitude, 1
	end

	local ratio = vector:Cross(vector_2).Magnitude / vector.Magnitude
	local unit = vector.Unit
	local dot = unit:Dot(vector_2)
	local ratio2 = dot / vector.Magnitude
	return ratio, ratio2
end

local function getDistanceAndScaleForRange(range, color: Color3)
	local minDistanceAndScaleBetweenColors = 10
	local v = 0

	for i = 1, #range - 1 do
		local distanceAndScaleBetweenColors, v2 = getDistanceAndScaleBetweenColors(range[i], range[i + 1], color)
		if distanceAndScaleBetweenColors < minDistanceAndScaleBetweenColors then
			minDistanceAndScaleBetweenColors = distanceAndScaleBetweenColors
			v = (i - 1 + v2) / (#range - 1)
		end
	end

	return minDistanceAndScaleBetweenColors, v
end

function SkinColorSliderUtils.colorAt(sequence, value: number)
	local keypoints = sequence.Keypoints
	local clamped = math.clamp(value, 0, 1)
	if clamped <= keypoints[1].Time then
		return keypoints[1].Value
	end
	if clamped >= keypoints[#keypoints].Time then
		return keypoints[#keypoints].Value
	end
	for i = 1, #keypoints - 1 do
		local keypoint = keypoints[i]
		local keypoint2 = keypoints[i + 1]
		if clamped >= keypoint.Time and clamped <= keypoint2.Time then
			local timeDifference = keypoint2.Time - keypoint.Time
			local alpha = if timeDifference > 0 then (clamped - keypoint.Time) / timeDifference else 0
			return keypoint.Value:Lerp(keypoint2.Value, alpha)
		end
	end
	return keypoints[#keypoints].Value
end

function SkinColorSliderUtils.valueFromAbsoluteX(x: number, guiObject): number
	local x2 = guiObject.AbsoluteSize.X
	if x2 <= 0 then
		return 0
	end
	return math.clamp((x - guiObject.AbsolutePosition.X) / x2, 0, 1)
end

function SkinColorSliderUtils.convertDefaultBodyColorRanges(DefaultBodyColorRanges)
	local defaultBodyColorRanges = table.create(#DefaultBodyColorRanges)
	for _, range in DefaultBodyColorRanges do
		table.insert(defaultBodyColorRanges, {
			rangeId = range[1]:ToHex(),
			range = range,
		})
	end
	return defaultBodyColorRanges
end

function SkinColorSliderUtils.getDefaultRangeStructs()
	if currentBodyColorRanges ~= nil then
		return currentBodyColorRanges
	end

	local defaultBodyColorRanges = SkinColorSliderUtils.convertDefaultBodyColorRanges(DefaultBodyColorRanges)
	currentBodyColorRanges = defaultBodyColorRanges
	return defaultBodyColorRanges
end

function SkinColorSliderUtils.getRangeById(rangeId: string, items)
	for _, item in items do
		if item.rangeId == rangeId then
			return item.range
		end
	end
	return nil
end

function SkinColorSliderUtils.rangeToColorSequence(colors): ColorSequence
	if #colors == 1 then
		return ColorSequence.new(colors[1])
	end

	local colorSequenceKeypoints = table.create(#colors)
	for i, color in colors do
		local time = (i - 1) / (#colors - 1)
		colorSequenceKeypoints[i] = ColorSequenceKeypoint.new(time, color)
	end
	return ColorSequence.new(colorSequenceKeypoints)
end

function SkinColorSliderUtils.getColorAtValueInRange(range, value: number)
	return SkinColorSliderUtils.colorAt(SkinColorSliderUtils.rangeToColorSequence(range), value)
end

function SkinColorSliderUtils.getSwatchDisplayColorForRangeId(rangeId: string, p)
	local items = p or SkinColorSliderUtils.getDefaultRangeStructs()
	local range = SkinColorSliderUtils.getRangeById(rangeId, items)
	if range == nil then
		return nil
	end
	return SkinColorSliderUtils.getColorAtValueInRange(range, 0.5)
end

function SkinColorSliderUtils.getFallbackSkinColorSelection(p)
	local entry = (p or SkinColorSliderUtils.getDefaultRangeStructs())[9]
	if entry == nil then
		return nil, 0.5
	end
	return entry.rangeId, 0.5
end

function SkinColorSliderUtils.findRangeAndSliderValueForColor3(color: Color3, items)
	local minDistanceAndScale = 10
	local v = 0
	local rangeId

	for _, item in items do
		local distanceAndScale, v2 = getDistanceAndScaleForRange(item.range, color)
		if distanceAndScale < minDistanceAndScale then
			minDistanceAndScale = distanceAndScale
			v = v2
			rangeId = item.rangeId
		end
	end

	return rangeId, v
end

return SkinColorSliderUtils