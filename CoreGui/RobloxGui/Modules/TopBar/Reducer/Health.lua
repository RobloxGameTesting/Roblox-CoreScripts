local CorePackages = game:GetService("CorePackages")

local Rodux = require(CorePackages.Packages.Rodux)

local Actions = script.Parent.Parent.Actions
local UpdateHealth = require(Actions.UpdateHealth)
local SetIsDead = require(Actions.SetIsDead)

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeHealthBar = CoreGuiCommon.Flags.FFlagTopBarSignalizeHealthBar

if FFlagTopBarSignalizeHealthBar then
	return nil
end

local v = {
	isDead = false,
	currentHealth = 100,
	maxHealth = 100,
}

local reducer = Rodux.createReducer(v, {
	[UpdateHealth.name] = function(p, p2)
		return {
			isDead = p.isDead,
			currentHealth = p2.health,
			maxHealth = p2.maxHealth,
		}
	end,

	[SetIsDead.name] = function(p, p2)
		return {
			isDead = p2.isDead,
			currentHealth = p.currentHealth,
			maxHealth = p.maxHealth,
		}
	end,
})

return reducer