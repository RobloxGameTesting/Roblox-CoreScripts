local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiActionType = SduiCoreSystem.SduiActionType

local isGameItemType = require(ExperienceStoreServerDrivenUi.Utils.isGameItemType)
local navigateToGameItemDetails = require(ExperienceStoreServerDrivenUi.Navigation.navigateToGameItemDetails)
local navigateToLegacyGameItemPage = require(ExperienceStoreServerDrivenUi.Navigation.navigateToLegacyGameItemPage)

local FFlagEnableGameItemDetailsSdui = require(parent.SharedFlags).FFlagEnableGameItemDetailsSdui
local FStringGameItemDetailsIxpLayer = require(ExperienceStoreServerDrivenUi.Flags.FStringGameItemDetailsIxpLayer)

local function reportInvalidParam(p, propName: string, p2) -- 3 equivalent calls inferred from this helper
	p.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
		name = SduiActionType.OpenGameItemDetails,
		message = `Invalid or missing {propName}: {tostring(p2)}`,
		propName = propName,
	}, p.appPage)
end

local function SduiOpenGameItemDetailsAction(p, p2, p3)
	local actionParams = p and p.actionParams
	if actionParams == nil then
		p3.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenGameItemDetails,
			message = "Missing actionParams",
		}, p3.appPage)
		return
	end

	local itemId = actionParams.itemId
	if typeof(itemId) ~= "string" or itemId == "" then
		reportInvalidParam(p3, "itemId", itemId) -- inferred equivalent call
		return
	end

	local itemType = actionParams.itemType
	if not isGameItemType(itemType) then
		reportInvalidParam(p3, "itemType", itemType) -- inferred equivalent call
		return
	end

	local universeId = actionParams.universeId
	if typeof(universeId) ~= "string" or universeId == "" then
		reportInvalidParam(p3, "universeId", universeId) -- inferred equivalent call
	else
		if FStringGameItemDetailsIxpLayer ~= "" then
			local ixpServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper
			ixpServiceWrapper:LogFlagLinkedUserLayerExposure(FStringGameItemDetailsIxpLayer)
		end

		local v = {
			itemType = itemType,
			itemId = itemId,
			universeId = universeId,
		}
		if FFlagEnableGameItemDetailsSdui then
			navigateToGameItemDetails(p3.dependencies.getNavigation(), v)
		else
			local result = navigateToLegacyGameItemPage(p3, p2, v)
			if result ~= nil then
				p3.dependencies.logger.reportError(SduiErrorType.FailedToExecuteAction, {
					name = SduiActionType.OpenGameItemDetails,
					message = `Couldn't open the legacy page for item {itemId}: {result}`,
				}, p3.appPage)
			end
		end
	end
end

return SduiOpenGameItemDetailsAction