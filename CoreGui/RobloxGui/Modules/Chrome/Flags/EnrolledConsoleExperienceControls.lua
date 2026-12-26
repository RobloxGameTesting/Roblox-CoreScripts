local CorePackages = game:GetService("CorePackages")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableInExperienceHandheldControls = SharedFlags.FFlagEnableInExperienceHandheldControls

local parent = script.Parent.Parent.Parent
local chrome = parent.Chrome
local FFlagUnibarMenuOpenHamburger = require(chrome.Flags.FFlagUnibarMenuOpenHamburger)
local FFlagUnibarMenuOpenSubmenu = require(chrome.Flags.FFlagUnibarMenuOpenSubmenu)

local v = FFlagUnibarMenuOpenHamburger or FFlagUnibarMenuOpenSubmenu

return v or FFlagEnableInExperienceHandheldControls