local CorePackages = game:GetService("CorePackages")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls

local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeHealthBar = CoreGuiCommon.Flags.FFlagTopBarSignalizeHealthBar

local defineFastFlag = game:DefineFastFlag("TopBarDeprecateCoreGuiRodux2", false)

return defineFastFlag and FFlagTopBarSignalizeHealthBar and FFlagEnableConsoleExpControls and Enabled()