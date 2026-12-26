local Moments = script:FindFirstAncestor("Moments")

local FFlagMomentsCreatorFollowPreference = require(Moments.Flags.FFlagMomentsCreatorFollowPreference)
local FeedTypes = require(script.Parent.FeedTypes)

local function createNoopTelemetry()
	return {
		logView = function(_, _) end,
		logAction = function(_, _, _)
			return nil
		end,
		logPreference = if FFlagMomentsCreatorFollowPreference then function(_, _) end else nil,
	}
end

local function createRecordingTelemetry()
	local views = {}
	local actions = {}
	local preferences = if FFlagMomentsCreatorFollowPreference then {} else nil

	return {
		views = views,
		actions = actions,
		preferences = preferences,
		logView = function(attribution, info)
			table.insert(views, { attribution = attribution, info = info })
		end,
		logAction = function(actionType, attribution, payload)
			table.insert(actions, { actionType = actionType, attribution = attribution, payload = payload })

			return nil
		end,
		logPreference = if FFlagMomentsCreatorFollowPreference
			then function(preferenceType, attribution)
				local list = assert(preferences, "Expected preference records when preferences are enabled")
				table.insert(list, { preferenceType = preferenceType, attribution = attribution })
			end
			else nil,
	}
end

return {
	createNoopTelemetry = createNoopTelemetry,
	createRecordingTelemetry = createRecordingTelemetry,
}