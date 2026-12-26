local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")

local parent = AvatarExperienceRodux.Parent
local Rodux = require(parent.Rodux)

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXDurablesForMIS = AvatarExperienceFlags.FFlagAXDurablesForMIS

local OutfitTryOn = require(AvatarExperienceRodux.Types.OutfitTryOn)

return Rodux.makeActionCreator(
	script.Name,
	function(
		itemType,
		itemSubType: string,
		itemId: string,
		selectedInTryOnManager: boolean,
		overrideOrder: number?,
		bundleInfo,
		widgetInfo,
		receivedBundleInfo: boolean,
		isRecolorable: boolean?,
		bundleItems,
		resetTryOnsBeforeToggleOn: boolean?,
		p: number?
	)
		return {
			itemType = itemType,
			itemSubType = itemSubType,
			itemId = itemId,
			selectedInTryOnManager = selectedInTryOnManager,
			overrideOrder = overrideOrder,
			bundleInfo = bundleInfo,
			widgetInfo = widgetInfo,
			receivedBundleInfo = receivedBundleInfo,
			isRecolorable = isRecolorable,
			bundleItems = bundleItems,
			resetTryOnsBeforeToggleOn = resetTryOnsBeforeToggleOn,
			selectedTimedOptionIndex = if FFlagAXDurablesForMIS then p else nil,
		}
	end
)