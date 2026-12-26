local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local StarterGui = game:GetService("StarterGui")

local Modules = RobloxGui.Modules
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)

local parent = script.Parent.Parent
local parent2 = parent.Parent

local UpdateCoreGuiEnabled = require(parent2.Actions.UpdateCoreGuiEnabled)

local EventConnection = require(parent2.Parent.Common.EventConnection)

local FFlagMountCoreGuiBackpack = require(Modules.Flags.FFlagMountCoreGuiBackpack)
local FFlagTopBarDeprecateCoreGuiRodux = require(parent2.Flags.FFlagTopBarDeprecateCoreGuiRodux)

if FFlagTopBarDeprecateCoreGuiRodux then
	return nil
end

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeHealthBar = CoreGuiCommon.Flags.FFlagTopBarSignalizeHealthBar

local CoreGuiConnector = Roact.PureComponent:extend("CoreGuiConnector")

CoreGuiConnector.validateProps = t.strictInterface({ updateCoreGuiEnabled = t.callback })

function CoreGuiConnector:didMount()
	local enumItems = Enum.CoreGuiType:GetEnumItems()
	for _, enumItem in ipairs(enumItems) do
		if
			(not FFlagMountCoreGuiBackpack or enumItem ~= Enum.CoreGuiType.Backpack)
			and (not FFlagTopBarSignalizeHealthBar or enumItem ~= Enum.CoreGuiType.Health)
			and enumItem ~= Enum.CoreGuiType.All
		then
			self.props.updateCoreGuiEnabled(enumItem, StarterGui:GetCoreGuiEnabled(enumItem))
		end
	end
end

function CoreGuiConnector:render()
	return Roact.createFragment({
		CoreGuiChangedConnection = Roact.createElement(EventConnection, {
			event = StarterGui.CoreGuiChangedSignal,
			callback = function(coreGuiType, p)
				if FFlagMountCoreGuiBackpack then
					if coreGuiType ~= Enum.CoreGuiType.Backpack then
						self.props.updateCoreGuiEnabled(coreGuiType, p)
					end
				else
					self.props.updateCoreGuiEnabled(coreGuiType, p)
				end
			end,
		}),
	})
end

local function mapDispatchToProps(callback)
	return {
		updateCoreGuiEnabled = function(a, b)
			return callback(UpdateCoreGuiEnabled(a, b))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(nil, mapDispatchToProps)(CoreGuiConnector)