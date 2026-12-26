game:DefineFastFlag("InGameLargerRobuxUpsellIXP", false)
game:DefineFastFlag("InGameLargerRobuxUpsellIXPRolledOut", false)
game:DefineFastFlag("InGameLargerRobuxUpsellEnabled", false)
game:DefineFastString("InGameLargerRobuxUpsellIXPLayerParam", "isInExperiment")

local function isEnabledForAll() -- 3 equivalent calls inferred from this helper
	return game:GetFastFlag("InGameLargerRobuxUpsellEnabled")
end

local function isRolledOut() -- 1 equivalent call inferred from this helper
	return isEnabledForAll() or game:GetFastFlag("InGameLargerRobuxUpsellIXPRolledOut") -- inferred equivalent call
end

local function isEnabled() -- 1 equivalent call inferred from this helper
	return isEnabledForAll() or game:GetFastFlag("InGameLargerRobuxUpsellIXP") -- inferred equivalent call
end

local function isUserEnrolled(options)
	if isEnabledForAll() then -- inferred equivalent call
		return true
	elseif not isEnabled() then -- inferred equivalent call
		return false
	end

	options = options or {}

	local inGameLargerRobuxUpsellIXPLayerParam = game:GetFastString("InGameLargerRobuxUpsellIXPLayerParam")

	if options[inGameLargerRobuxUpsellIXPLayerParam] == nil then
		return isRolledOut() -- inferred equivalent call
	end
	return options[inGameLargerRobuxUpsellIXPLayerParam]
end

return {
	isEnabled = isEnabled,
	isEnabledForAll = isEnabledForAll,
	isUserEnrolled = isUserEnrolled,
}