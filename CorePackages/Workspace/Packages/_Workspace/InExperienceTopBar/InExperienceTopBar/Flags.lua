local InExperienceTopBar = script:FindFirstAncestor("InExperienceTopBar")
local parent = InExperienceTopBar.Parent

local Enabled = require(parent.Chrome).Enabled
local SharedFlags = require(parent.SharedFlags)

local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagAddUILessMode = SharedFlags.FFlagAddUILessMode
local FFlagFixBulkPurchaseTopBarObfuscation = SharedFlags.FFlagFixBulkPurchaseTopBarObfuscation

local CoreGuiCommon = require(parent.CoreGuiCommon)
local FFlagTopBarSignalizeKeepOutAreas = CoreGuiCommon.Flags.FFlagTopBarSignalizeKeepOutAreas
local FFlagTopBarSignalizeMenuOpen = CoreGuiCommon.Flags.FFlagTopBarSignalizeMenuOpen
local FFlagTopBarSignalizeScreenSize = CoreGuiCommon.Flags.FFlagTopBarSignalizeScreenSize

local fFlagTopBarSignalizeSetCores = game:DefineFastFlag("TopBarSignalizeSetCores", false)
local defineFastFlag = game:DefineFastFlag("TopBarRefactor2", false)
return {
	FFlagExperienceAgeRatingBadge = game:DefineFastFlag("ExperienceAgeRatingBadge2", false),

	FFlagTopBarSignalizeSetCores = fFlagTopBarSignalizeSetCores,
	FFlagTopBarRefactor = defineFastFlag
		and FFlagFixBulkPurchaseTopBarObfuscation
		and Enabled()
		and FFlagTopBarSignalizeKeepOutAreas
		and FFlagTopBarSignalizeMenuOpen
		and FFlagTopBarSignalizeScreenSize
		and FFlagEnableConsoleExpControls
		and not FFlagAddUILessMode,
}