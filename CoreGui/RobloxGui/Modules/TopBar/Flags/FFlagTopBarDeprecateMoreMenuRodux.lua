local CorePackages = game:GetService("CorePackages")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls

local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled

local defineFastFlag = game:DefineFastFlag("TopBarDeprecateMoreMenuRodux2", false)

return defineFastFlag and FFlagEnableConsoleExpControls and Enabled()