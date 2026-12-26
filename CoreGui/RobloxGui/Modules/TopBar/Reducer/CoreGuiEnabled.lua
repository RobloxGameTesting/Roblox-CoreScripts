local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Rodux = require(CorePackages.Packages.Rodux)
local Cryo = require(CorePackages.Packages.Cryo)

local parent = script.Parent.Parent

local FFlagTopBarDeprecateCoreGuiRodux = require(parent.Flags.FFlagTopBarDeprecateCoreGuiRodux)

if FFlagTopBarDeprecateCoreGuiRodux then
	return nil
end

local actions = parent.Actions
local UpdateCoreGuiEnabled = require(actions.UpdateCoreGuiEnabled)
local FFlagMountCoreGuiBackpack = require(RobloxGui.Modules.Flags.FFlagMountCoreGuiBackpack)

local v
if FFlagMountCoreGuiBackpack then
	v = {
		[Enum.CoreGuiType.PlayerList] = true,
		[Enum.CoreGuiType.Health] = true,
		[Enum.CoreGuiType.Chat] = true,
		[Enum.CoreGuiType.EmotesMenu] = true,
	}
else
	v = {
		[Enum.CoreGuiType.PlayerList] = true,
		[Enum.CoreGuiType.Health] = true,
		[Enum.CoreGuiType.Backpack] = true,
		[Enum.CoreGuiType.Chat] = true,
		[Enum.CoreGuiType.EmotesMenu] = true,
	}
end

local reducer = Rodux.createReducer(v, {
	[UpdateCoreGuiEnabled.name] = function(items, p)
		if p.coreGuiType == Enum.CoreGuiType.All then
			local result = {}
			for k, _ in pairs(items) do
				result[k] = p.enabled
			end
			return result
		end
		return Cryo.Dictionary.join(items, { [p.coreGuiType] = p.enabled })
	end,
})

return reducer