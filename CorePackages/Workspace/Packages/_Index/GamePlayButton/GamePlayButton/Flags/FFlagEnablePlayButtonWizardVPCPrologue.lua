local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local AmpUpsell = require(parent.AmpUpsell)

local defineFastFlag = game:DefineFastFlag("EnablePlayButtonWizardVPCPrologue", false)

return defineFastFlag
	and AmpUpsell.GetFFlagEnableAmpVPCPrologue()
	and AmpUpsell.GetFFlagEnableReusableVPCPrologue()
	and AmpUpsell.GetFFlagEnableAmpWizardVPCNavigationFix()