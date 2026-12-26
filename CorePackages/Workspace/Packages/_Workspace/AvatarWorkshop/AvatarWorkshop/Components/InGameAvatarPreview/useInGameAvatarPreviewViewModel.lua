local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local FFlagAvatarWorkshopCompatibilityWarnings = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopCompatibilityWarnings)

local FFlagAvatarWorkshopDisableExperienceAvatarClassification = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopDisableExperienceAvatarClassification)
local FFlagAvatarWorkshopPreviewCategoryFocus = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopPreviewCategoryFocus)
local FFlagAvatarWorkshopPreviewAnimations = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopPreviewAnimations)
local FFlagAvatarWorkshopPreviewPanZoom = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopPreviewPanZoom)
local PreBuildFilterTypes = require(AvatarWorkshop.PreBuildFilters.PreBuildFilterTypes)
local createAvatarSettingsFilter = require(AvatarWorkshop.PreBuildFilters.AvatarSettings.createAvatarSettingsFilter)

local createExperienceAvatarSupportFilter = require(AvatarWorkshop.PreBuildFilters.ExperienceAvatarSupport.createExperienceAvatarSupportFilter)
local createExperienceAvatarSupportStore = require(AvatarWorkshop.Stores.Creators.createExperienceAvatarSupportStore)
local getExperienceAvatarSupportStore = require(AvatarWorkshop.Stores.Getters.getExperienceAvatarSupportStore)
local getAppliedExperienceAvatarSupport = require(AvatarWorkshop.Utils.AvatarCompatibility.getAppliedExperienceAvatarSupport)
local getInExperienceAvatarSettings = require(AvatarWorkshop.Utils.ExperienceAvatarSettings.getInExperienceAvatarSettings)

local useAvatarPreviewViewModel = require(AvatarWorkshop.Components.AvatarPreview.useAvatarPreviewViewModel)

local DataStatus = DataHydration.DataStatus
local useSignalState = SignalsReact.useSignalState

local function readInExperienceAvatarSettings()
	return getInExperienceAvatarSettings()
end

local function useInGameAvatarPreviewViewModel(props)
	local result = React.useState(readInExperienceAvatarSettings)
	local signalState = useSignalState(getExperienceAvatarSupportStore)
	local support = signalState.getSupport()
	local signalState2 = useSignalState(support.status)
	local signalState3 = useSignalState(support.data)
	local result2 = React.useMemo(function()
		if FFlagAvatarWorkshopCompatibilityWarnings then
			return getAppliedExperienceAvatarSupport(signalState3)
		end
		if signalState3 and FFlagAvatarWorkshopDisableExperienceAvatarClassification then
			return {
				supportType = signalState3.supportType,
				forcedRigType = signalState3.forcedRigType,
			}
		end
		return signalState3
	end, { signalState3 })

	React.useEffect(function()
		signalState.fetch()
	end, { signalState })

	local experienceAvatarSupportFilter = React.useMemo(function()
		return createExperienceAvatarSupportFilter(result2)
	end, { result2 })

	local avatarSettingsFilter = React.useMemo(function()
		return createAvatarSettingsFilter(result)
	end, { result })

	local preBuildFilters = props.preBuildFilters
	local clone = React.useMemo(function()
		local clone = if preBuildFilters then table.clone(preBuildFilters) else {}

		table.insert(clone, experienceAvatarSupportFilter)
		table.insert(clone, avatarSettingsFilter)
		return clone
	end, { preBuildFilters, experienceAvatarSupportFilter, avatarSettingsFilter })

	local isReady = signalState2 == DataStatus.Ready or signalState2 == DataStatus.Failed

	local previewProps

	if isReady then
		previewProps = {
			avatarState = props.avatarState,
			preBuildFilters = clone,
			followsCategory = if FFlagAvatarWorkshopPreviewCategoryFocus then true else nil,
			pageData = if FFlagAvatarWorkshopPreviewCategoryFocus then props.pageData else nil,
			allowsPanZoom = if FFlagAvatarWorkshopPreviewPanZoom then true else nil,
			playsPreviewAnimations = if FFlagAvatarWorkshopPreviewAnimations then true else nil,
			LayoutOrder = props.LayoutOrder,
		}
	else
		previewProps = nil
	end

	local v = {
		previewProps = previewProps,
		LayoutOrder = props.LayoutOrder,
		currentRigType = props.avatarState.rigType,
	}
	return v
end

return useInGameAvatarPreviewViewModel