local CorePackages = game:GetService("CorePackages")

local Rodux = require(CorePackages.Packages.Rodux)
local Cryo = require(CorePackages.Packages.Cryo)

local Package = script.Parent.Parent

local FFlagTopBarDeprecateDisplayOptionsRodux = require(Package.Flags.FFlagTopBarDeprecateDisplayOptionsRodux)

if FFlagTopBarDeprecateDisplayOptionsRodux then
	return nil
end

local Actions = Package.Actions
local SetMenuOpen = require(Actions.SetMenuOpen)
local SetTopBarEnabled = require(Actions.SetTopBarEnabled)
local SetSmallTouchDevice = require(Actions.SetSmallTouchDevice)
local SetScreenSize = require(Actions.SetScreenSize)
local SetKeepOutArea = require(Actions.SetKeepOutArea)
local RemoveKeepOutArea = require(Actions.RemoveKeepOutArea)
local SetInputType = require(Actions.SetInputType)
local SetInspectMenuOpen = require(Actions.SetInspectMenuOpen)
local SetGamepadMenuOpen = require(Actions.SetGamepadMenuOpen)
local SetGamepadNavigationDialogOpen = require(Actions.SetGamepadNavigationDialogOpen)
local FFlagGamepadNavigationDialogABTest = require(script.Parent.Parent.Flags.FFlagGamepadNavigationDialogABTest)

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeMenuOpen = CoreGuiCommon.Flags.FFlagTopBarSignalizeMenuOpen
local FFlagTopBarSignalizeKeepOutAreas = CoreGuiCommon.Flags.FFlagTopBarSignalizeKeepOutAreas
local FFlagTopBarSignalizeScreenSize = CoreGuiCommon.Flags.FFlagTopBarSignalizeScreenSize

local Constants = require(Package.Constants)
local InputType = Constants.InputType

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local v = {
	menuOpen = false,
	inspectMenuOpen = false,
	topbarEnabled = true,
	isSmallTouchDevice = false,
	screenSize = Vector2.new(0, 0),
	isGamepadMenuOpen = false,
	isGamepadNavigationDialogOpen = if FFlagGamepadNavigationDialogABTest then false else nil,
	keepOutAreas = {},
}

local reducer = Rodux.createReducer(v, {
	[FFlagTopBarSignalizeMenuOpen and "" or SetMenuOpen.name] = if FFlagTopBarSignalizeMenuOpen
		then nil
		else function(p, p2)
			local isGamepadMenuOpen = p.isGamepadMenuOpen
			if not p.menuOpen and p2.menuOpen then
				isGamepadMenuOpen = false
			end

			return Cryo.Dictionary.join(p, {
				menuOpen = p2.menuOpen,
				isGamepadMenuOpen = isGamepadMenuOpen,
			})
		end,

	[SetTopBarEnabled.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { topbarEnabled = p2.enabled })
	end,

	[SetSmallTouchDevice.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { isSmallTouchDevice = p2.isSmallTouchDevice })
	end,

	[FFlagTopBarSignalizeScreenSize and "" or SetScreenSize.name] = if FFlagTopBarSignalizeScreenSize
		then nil
		else function(p, p2)
			return Cryo.Dictionary.join(p, { screenSize = p2.screenSize })
		end,

	[FFlagTopBarSignalizeMenuOpen and "" or SetInspectMenuOpen.name] = if FFlagTopBarSignalizeMenuOpen
		then nil
		else function(p, p2)
			return Cryo.Dictionary.join(p, { inspectMenuOpen = p2.inspectMenuOpen })
		end,

	[SetGamepadMenuOpen.name] = function(p, p2)
		return Cryo.Dictionary.join(p, {
			isGamepadMenuOpen = p2.open,
			isGamepadNavigationDialogOpen = if FFlagGamepadNavigationDialogABTest then false else nil,
		})
	end,

	[SetGamepadNavigationDialogOpen.name] = if FFlagGamepadNavigationDialogABTest
		then function(p, p2)
			return Cryo.Dictionary.join(p, { isGamepadNavigationDialogOpen = p2.open })
		end
		else nil,

	[FFlagTopBarSignalizeKeepOutAreas and "" or SetKeepOutArea.name] = if FFlagTopBarSignalizeKeepOutAreas
		then nil
		else function(p, data)
			local clone = table.clone(p.keepOutAreas)
			clone[data.id] = {
				size = data.size,
				position = data.position,
			}

			return Cryo.Dictionary.join(p, { keepOutAreas = clone })
		end,

	[FFlagTopBarSignalizeKeepOutAreas and "" or RemoveKeepOutArea.name] = if FFlagTopBarSignalizeKeepOutAreas
		then nil
		else function(p, p2)
			local clone = table.clone(p.keepOutAreas)
			clone[p2.id] = nil

			return Cryo.Dictionary.join(p, { keepOutAreas = clone })
		end,
})

return reducer