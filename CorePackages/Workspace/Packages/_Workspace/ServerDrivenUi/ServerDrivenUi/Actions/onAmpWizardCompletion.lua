local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local AmpUpsell = require(parent.AmpUpsell)
local AccessResponseEnum = AmpUpsell.AmpEnums.AccessResponseEnum
local ActionStatusEnum = AmpUpsell.AmpEnums.ActionStatusEnum
local ActionTypeEnum = AmpUpsell.AmpEnums.ActionTypeEnum

local GameDetail = require(parent.GameDetail)
local AgeCheckUpsellDismissedData = GameDetail.AgeCheckUpsellDismissedData

local function onAmpWizardCompletion(p, dict)
	if p == AccessResponseEnum.Granted and dict and dict[ActionTypeEnum.AgeEstimation] == ActionStatusEnum.Success then
		AgeCheckUpsellDismissedData.setAgeCheckUpsellDismissed()
	end
end

return onAmpWizardCompletion