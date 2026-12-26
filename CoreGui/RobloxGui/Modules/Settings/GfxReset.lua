local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings

local defineFastFlag = game:DefineFastFlag("IGMResetGfxQuality", false)
local defineFastFlag2 = game:DefineFastFlag("IGMRevertGfxQuality", false)
local defineFastFlag3 = game:DefineFastFlag("IGMRevertGfxLv5Only", false)

local defineFastFlag4 = game:DefineFastFlag("IGMResetGfxLv5Only", false)
local defineFastFlag5 = game:DefineFastFlag("IGMAlwaysResetGfxLv5", false)
local defineFastInt = game:DefineFastInt("IGMTempOverrideGfxLv5", 0)

local function SavedQualitySettingEnumFromValue(qualityResetLevel) -- 1 equivalent call inferred from this helper
	local enumItems = Enum.SavedQualitySetting:GetEnumItems()
	for _, enumItem in enumItems do
		if enumItem.Value == qualityResetLevel then
			return enumItem
		end
	end
	return Enum.SavedQualitySetting.Automatic
end

local function RunGfxReset()
	local isQualityLevel5 = gameSettings.SavedQualityLevel == Enum.SavedQualitySetting.QualityLevel5

	if defineFastFlag5 and isQualityLevel5 then
		gameSettings.SavedQualityLevel = Enum.SavedQualitySetting.Automatic
	end

	if game:GetEngineFeature("QualityLevelReset") then
		if defineFastFlag2 then
			if gameSettings.QualityResetLevel >= 0 then
				local savedQualityLevel = SavedQualitySettingEnumFromValue(gameSettings.QualityResetLevel) -- inferred equivalent call

				if
					defineFastFlag3 and savedQualityLevel == Enum.SavedQualitySetting.QualityLevel5
					or defineFastFlag3 == false
				then
					gameSettings.SavedQualityLevel = savedQualityLevel
					gameSettings.QualityResetLevel = -1
				end
			end
		elseif defineFastFlag then
			local qualityResetLevel = gameSettings.QualityResetLevel

			if qualityResetLevel < 0 or qualityResetLevel == nil then
				local savedQualityLevel = gameSettings.SavedQualityLevel.Value
				if isQualityLevel5 and defineFastFlag4 or defineFastFlag4 == false then
					gameSettings.SavedQualityLevel = Enum.SavedQualitySetting.Automatic
				end
				gameSettings.QualityResetLevel = savedQualityLevel
			end
		end
	end
end

function applicationId(): number?
	local AppStorageService = game:GetService("AppStorageService")
	if not AppStorageService then
		return nil
	end

	local appInstallationId = AppStorageService:GetItem("AppInstallationId")
	local typeName = typeof(appInstallationId)

	if typeName == "number" then
		return tonumber(appInstallationId) or nil
	end

	if typeName == "string" then
		if string.len(appInstallationId) <= 0 then
			return nil
		end

		local result = string.len(tostring(1000))

		return tonumber(string.sub(appInstallationId, -result))
	end
	return nil
end

local function TemporaryOverride(savedQualitySetting)
	local remainder = ((applicationId() or 0) + 329) % 1000
	if
		remainder < defineFastInt
		and (
			savedQualitySetting == Enum.SavedQualitySetting.QualityLevel5
			or savedQualitySetting == Enum.SavedQualitySetting.QualityLevel5.Value
		)
	then
		return true, Enum.SavedQualitySetting.Automatic.Value
	end

	return false, Enum.SavedQualitySetting.Automatic.Value
end

return {
	RunGfxReset = RunGfxReset,
	TemporaryOverride = TemporaryOverride,
}