local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local GameConfigurationActions = require(BuildExperience.utils.GameConfigurationActions)
local ConfigurationActionTelemetry = require(BuildExperience.Telemetry.ConfigurationActionTelemetry)
local FFlagBuildExperienceActionOutcomeTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceActionOutcomeTelemetry)

local Action = ConfigurationActionTelemetry.Action
local FailureReason = ConfigurationActionTelemetry.FailureReason

local function useArchiveGameFlow(p)
	local universeId, setUniverseId = React.useState(nil)

	local context = if FFlagBuildExperienceActionOutcomeTelemetry then p.context else nil

	local requestArchive = React.useCallback(function(p: number)
		setUniverseId(p)
	end, {})

	local cancel = React.useCallback(function()
		setUniverseId(nil)
	end, {})

	local confirm = React.useCallback(function()
		if universeId ~= nil then
			local v = if FFlagBuildExperienceActionOutcomeTelemetry then { universeId = universeId } else nil

			if FFlagBuildExperienceActionOutcomeTelemetry then
				ConfigurationActionTelemetry.sendClick(Action.ArchiveGame, v, context)
			end
			local archiveGame = GameConfigurationActions.archiveGame(universeId)
			if FFlagBuildExperienceActionOutcomeTelemetry then
				archiveGame:andThen(function()
					ConfigurationActionTelemetry.sendSuccess(Action.ArchiveGame, v, context)
				end)
					:catch(function(err)
						ConfigurationActionTelemetry.sendFailure(
							Action.ArchiveGame,
							v,
							{ reason = FailureReason.RequestFailed, error = err },
							context
						)
					end)
			end
		end
		setUniverseId(nil)
	end, { universeId, context })

	return {
		isOpen = universeId ~= nil,
		requestArchive = requestArchive,
		confirm = confirm,
		cancel = cancel,
	}
end

return useArchiveGameFlow