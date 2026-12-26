local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local parent = SduiCoreSystem.Parent
local ArgCheck = require(parent.ArgCheck)
local Display = require(parent.Display)
local GetDisplayStore = Display.GetDisplayStore

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiConditionalPropTypes = require(SduiCoreSystem.ConditionalProps.SduiConditionalPropTypes)
local SduiConditionKey = SduiConditionalPropTypes.SduiConditionKey
local SduiErrors = require(SduiCoreSystem.SduiErrors)

local defineFastString = game:DefineFastString("SduiForcePerfLevel", "")

local defineFastString2 = game:DefineFastString("SduiForceImageQualityLevel", "")

local v = {
	low = 1,
	Low = 1,
	medium = 2,
	Medium = 2,
	high = 3,
	High = 3,
}

local byDeviceLevel = {
	[Enum.DeviceLevel.Low] = 1,
	[Enum.DeviceLevel.Medium] = 2,
	[Enum.DeviceLevel.High] = 3,
}

local devicePerformanceValue
local v2

local function getDevicePerformanceValue()
	if devicePerformanceValue == nil then
		if defineFastString ~= "" then
			devicePerformanceValue = v[defineFastString] or 3
		else
			local deviceLevel = UserInputService:GetDeviceLevel()
			devicePerformanceValue = byDeviceLevel[deviceLevel] or 3
		end
	end
	return devicePerformanceValue
end

local function getImageQualityValue()
	if defineFastString2 ~= "" then
		return v[defineFastString2] or 3
	elseif devicePerformanceValue == nil then
		if defineFastString ~= "" then
			devicePerformanceValue = v[defineFastString] or v.High
		else
			local deviceLevel = UserInputService:GetDeviceLevel()
			devicePerformanceValue = byDeviceLevel[deviceLevel] or v.High
		end
	end
	local currentDevicePerformanceValue = devicePerformanceValue

	if currentDevicePerformanceValue == 1 then
		return 1
	elseif currentDevicePerformanceValue == 2 then
		return 2
	elseif currentDevicePerformanceValue == 3 then
		if v2 == nil then
			v2 = GuiService:GetResolutionScale()
		end
		if v2 >= 2 then
			return 3
		end
		return 2
	end

	ArgCheck.assert(true, `Unexpected performanceLevel {currentDevicePerformanceValue}`)
	return 3
end

local function shouldFailConditionEarly(name: string, value, p): boolean
	if name == "performanceLevel" then
		if devicePerformanceValue == nil then
			if defineFastString ~= "" then
				devicePerformanceValue = v[defineFastString] or v.High
			else
				local deviceLevel = UserInputService:GetDeviceLevel()
				devicePerformanceValue = byDeviceLevel[deviceLevel] or v.High
			end
		end
		local currentDevicePerformanceValue = devicePerformanceValue

		local entry = v[value]
		if not entry then
			p.dependencies.logger.reportError(SduiErrors.SduiErrorType.InvalidResponsiveCondition, {
				name = name,
				value = value,
			}, p.appPage)
			return false
		end
		return currentDevicePerformanceValue ~= entry
	elseif name == "imageQualityLevel" then
		local imageQualityValue = getImageQualityValue()
		local entry = v[value]
		if not entry then
			p.dependencies.logger.reportError(SduiErrors.SduiErrorType.InvalidResponsiveCondition, {
				name = name,
				value = value,
			}, p.appPage)
			return false
		end
		return imageQualityValue ~= entry
	end
	return false
end

local function shouldIncludeKey(kind: string): boolean
	if kind == "imageQualityLevel" or kind == "performanceLevel" then
		return false
	end
	return true
end

local function adaptThumbnailDimensions(p: number, p2: number, p3: number, p4: number, kind: string): (number, number)
	local imageQualityValue = getImageQualityValue()
	if imageQualityValue == 3 then
		return p, p2
	elseif imageQualityValue == 1 then
		return p3, p4
	elseif imageQualityValue == 2 then
		if p == 1320 and p2 == 440 then
			if p3 <= 660 and p4 <= 220 then
				return 660, 220
			end
		elseif p == 384 and p2 == 216 then
			if (kind == "GameThumbnail" or kind == "Asset") and p3 <= 256 and p4 <= 144 then
				return 256, 144
			end
		elseif p == 768 and p2 == 432 or p == 576 and p2 == 324 then
			if (kind == "GameThumbnail" or kind == "Asset") and p3 <= 384 and p4 <= 216 then
				return 384, 216
			end
		elseif p == 512 and p2 == 512 then
			if kind == "GameIcon" and p3 <= 256 and p4 <= 256 then
				return 256, 256
			end
		elseif p == 700 and p2 == 700 and kind == "Asset" and p3 <= 420 and p4 <= 420 then
			return 420, 420
		end
	else
		ArgCheck.assert(true, `Unexpected imageQualityLevel {imageQualityValue}`)
	end

	return p, p2
end

local function checkResponsiveConditions(items, vector: Vector2, p: string, p2: string, flag: boolean, p3)
	local founds = {}
	if not items then
		return founds
	end
	assert(items, "allConditionalProps must exist")
	for k, item in items do
		local found
		if item.conditions then
			for name, condition in item.conditions do
				if name == SduiConditionKey.minScreenWidth then
					if condition > vector.X then
						found = true
						break
					end
				elseif name == SduiConditionKey.maxScreenWidth then
					if condition < vector.X then
						found = true
						break
					end
				elseif name == SduiConditionKey.isPortrait then
					if condition and vector.X > vector.Y then
						found = true
						break
					elseif not condition and vector.X < vector.Y then
						found = true
						break
					end
				elseif name == SduiConditionKey.lastInput then
					if condition ~= p then
						found = true
						break
					end
				elseif name == SduiConditionKey.preferredInput then
					if condition ~= p2 then
						found = true
						break
					end
				elseif name == SduiConditionKey.isSpatial then
					if not flag and condition or flag and not condition then
						found = true
						break
					end
				elseif name == SduiConditionKey.imageQualityLevel then
					local imageQualityValue = getImageQualityValue()
					local entry = v[condition]
					if not entry then
						p3.dependencies.logger.reportError(
							SduiErrors.SduiErrorType.InvalidResponsiveCondition,
							{
								name = name,
								value = condition,
							},
							p3.appPage
						)
						found = true
						break
					elseif imageQualityValue ~= entry then
						found = true
						break
					end
				elseif name == SduiConditionKey.performanceLevel then
					if devicePerformanceValue == nil then
						if defineFastString ~= "" then
							devicePerformanceValue = v[defineFastString] or v.High
						else
							local deviceLevel = UserInputService:GetDeviceLevel()
							devicePerformanceValue = byDeviceLevel[deviceLevel] or v.High
						end
					end
					local currentDevicePerformanceValue = devicePerformanceValue

					local entry = v[condition]
					if not entry then
						p3.dependencies.logger.reportError(
							SduiErrors.SduiErrorType.InvalidResponsiveCondition,
							{
								name = name,
								value = condition,
							},
							p3.appPage
						)
						found = true
						break
					end

					if currentDevicePerformanceValue ~= entry then
						found = true
						break
					end
				end
			end
		end
		founds[k] = found
	end
	return founds
end

local function isPortraitOrientation(): boolean
	local viewportSize = GetDisplayStore(false).getViewportSize(false)
	return viewportSize.X < viewportSize.Y
end

return {
	shouldIncludeKey = shouldIncludeKey,
	shouldFailConditionEarly = shouldFailConditionEarly,
	PERF_KEY = "performanceLevel",
	IMAGE_QUALITY_KEY = "imageQualityLevel",

	setDeviceLevelValueForTests = function(deviceLevelValueForTests: number?)
		devicePerformanceValue = deviceLevelValueForTests
	end,

	setResolutionScaleForTests = function(resolutionScaleForTests: number?)
		v2 = resolutionScaleForTests
	end,
	adaptThumbnailDimensions = adaptThumbnailDimensions,
	checkResponsiveConditions = checkResponsiveConditions,
	isPortraitOrientation = isPortraitOrientation,
}