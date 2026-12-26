local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Cryo = InGameMenuDependencies.Cryo
local Rodux = InGameMenuDependencies.Rodux

local Package = script.Parent.Parent

local SetRespawning = require(Package.Actions.SetRespawning)
local SetRespawnBehavior = require(Package.Actions.SetRespawnBehavior)
local SetMenuOpen = require(Package.Actions.SetMenuOpen)
local SetCurrentPage = require(Package.Actions.SetCurrentPage)

return Rodux.createReducer(
	{ dialogOpen = false, enabled = true, customCallback = nil },
	{
		[SetRespawning.name] = function(p, p2)
			return Cryo.Dictionary.join(p, { dialogOpen = p2.respawning })
		end,
		[SetMenuOpen.name] = function(p, p2)
			if not p2.menuOpen then
				return Cryo.Dictionary.join(p, { dialogOpen = false })
			end

			return p
		end,

		[SetCurrentPage.name] = function(p, _)
			return Cryo.Dictionary.join(p, { dialogOpen = false })
		end,

		[SetRespawnBehavior.name] = function(p, p2)
			local dialogOpen = p.dialogOpen

			if not p2.respawnEnabled then
				dialogOpen = false
			end

			return {
				customCallback = p2.customCallback,
				enabled = p2.respawnEnabled,
				dialogOpen = dialogOpen,
			}
		end,
	}
)