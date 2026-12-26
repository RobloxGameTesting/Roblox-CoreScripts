local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local ComponentRegistry = require(AmpV2Wizard.ComponentRegistry)
local Types = require(AmpV2Wizard.Types)
local getFFlagAmpV2WizardDebugUnknownNodes = require(AmpV2Wizard.getFFlagAmpV2WizardDebugUnknownNodes)
local isParentModeThemedNode = require(AmpV2Wizard.isParentModeThemedNode)
local getParentModeChromeThemeStore = require(AmpV2Wizard.getParentModeChromeThemeStore)
local FFlagAmpV2WizardServerParentFacing = require(AmpV2Wizard.FFlagAmpV2WizardServerParentFacing)
local usePresentedOverPage = require(AmpV2Wizard.usePresentedOverPage)

local function useSyncParentModeChromeTheme(flag: boolean, flag2: boolean, p, p2: string?, p3, p4)
	local isActive = false
	local v = not flag and not flag2 and p ~= nil and (p3 ~= nil or getFFlagAmpV2WizardDebugUnknownNodes())
	if v then
		local v2 = if p4 ~= nil then p4.node else p
		if FFlagAmpV2WizardServerParentFacing then
			isActive = v2.behavior ~= nil and v2.behavior.parentFacing == true
		else
			isActive = isParentModeThemedNode(v2.type, p2)
		end
	end

	React.useLayoutEffect(function()
		getParentModeChromeThemeStore(false).setIsActive(isActive)
	end, { isActive })

	React.useLayoutEffect(function()
		return function()
			getParentModeChromeThemeStore(false).setIsActive(false)
		end
	end, {})
end

return useSyncParentModeChromeTheme