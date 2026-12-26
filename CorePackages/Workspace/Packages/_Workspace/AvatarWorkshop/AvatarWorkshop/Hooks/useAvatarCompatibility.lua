local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local FFlagAvatarWorkshopCompatibilityWarnings = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopCompatibilityWarnings)
local AvatarCompatibilityState = require(AvatarWorkshop.Enums.AvatarCompatibilityState)
local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local getExperienceAvatarSupportStore = require(AvatarWorkshop.Stores.Getters.getExperienceAvatarSupportStore)
local createAvatarSettingsFilter = require(AvatarWorkshop.PreBuildFilters.AvatarSettings.createAvatarSettingsFilter)

local createExperienceAvatarSupportFilter = require(AvatarWorkshop.PreBuildFilters.ExperienceAvatarSupport.createExperienceAvatarSupportFilter)
local PreBuildFilterTypes = require(AvatarWorkshop.PreBuildFilters.PreBuildFilterTypes)
local getAppliedExperienceAvatarSupport = require(AvatarWorkshop.Utils.AvatarCompatibility.getAppliedExperienceAvatarSupport)
local getAvatarCompatibilityState = require(AvatarWorkshop.Utils.AvatarCompatibility.getAvatarCompatibilityState)
local isAvatarStateAffected = require(AvatarWorkshop.Utils.AvatarCompatibility.isAvatarStateAffected)
local createExperienceAvatarSupportStore = require(AvatarWorkshop.Stores.Creators.createExperienceAvatarSupportStore)
local ExperienceAvatarSettingsTypes = require(AvatarWorkshop.Utils.ExperienceAvatarSettings.ExperienceAvatarSettingsTypes)
local getInExperienceAvatarSettings = require(AvatarWorkshop.Utils.ExperienceAvatarSettings.getInExperienceAvatarSettings)

local useSignalState = SignalsReact.useSignalState

local function dropsClassifiedParts(appliedExperienceAvatarSupport): boolean -- 2 equivalent calls inferred from this helper
	return appliedExperienceAvatarSupport ~= nil
		and (
			appliedExperienceAvatarSupport.unobservedAssetTypes ~= nil
			and #appliedExperienceAvatarSupport.unobservedAssetTypes > 0
			or appliedExperienceAvatarSupport.isLayeredClothingObserved == false
			or appliedExperienceAvatarSupport.isFacialAnimationObserved == false
		)
end

local function changesAvatarInPlace(p, appliedExperienceAvatarSupport) -- 1 equivalent call inferred from this helper
	local animationPacksMode = p.animationPacksMode
	return p.scaleLimits ~= nil
		or dropsClassifiedParts(appliedExperienceAvatarSupport) -- inferred equivalent call
		or animationPacksMode ~= nil
			and (
				animationPacksMode == Enum.AvatarSettingsAnimationPacksMode.StandardR15
				or animationPacksMode == Enum.AvatarSettingsAnimationPacksMode.StandardR6
			)
end

local function useAvatarCompatibility(p)
	local signalState = useSignalState(getExperienceAvatarSupportStore)
	local support = signalState.getSupport()
	local signalState2 = useSignalState(support.status)
	local signalState3 = useSignalState(support.data)

	React.useEffect(function()
		signalState.fetch()
	end, { signalState })

	return React.useMemo(function()
		local result = getInExperienceAvatarSettings()
		local avatarCompatibilityState = getAvatarCompatibilityState(signalState2, signalState3, result, p)
		if not FFlagAvatarWorkshopCompatibilityWarnings then
			return { state = avatarCompatibilityState }
		end

		local appliedExperienceAvatarSupport = getAppliedExperienceAvatarSupport(signalState3)
		local result2 = changesAvatarInPlace(result, appliedExperienceAvatarSupport) -- inferred equivalent call
		local filters = {
			createExperienceAvatarSupportFilter(appliedExperienceAvatarSupport),
			createAvatarSettingsFilter(result),
		}
		local isModified = avatarCompatibilityState == AvatarCompatibilityState.Modified
		local text = isModified and "full"
			or dropsClassifiedParts(appliedExperienceAvatarSupport) and "assets" -- inferred equivalent call
			or "inPlace"
		local v = not isModified
			and avatarCompatibilityState ~= nil
			and avatarCompatibilityState ~= AvatarCompatibilityState.PresetAvatars
			and result2

		local dict = {}
		setmetatable(dict, { __mode = "k" })
		return {
			state = avatarCompatibilityState,
			isAvatarAffected = function(key)
				if not isModified and not v then
					return false
				end
				local v2 = dict[key]
				if v2 == nil then
					v2 = isAvatarStateAffected(key, filters, text)
					dict[key] = v2
				end
				return v2
			end,
		}
	end, { signalState2, signalState3, p })
end

return useAvatarCompatibility