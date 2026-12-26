local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Localization = require(parent.Localization)
local React = require(parent.React)

local commentTimestamp = require(script.Parent.commentTimestamp)

local useLocalization = Localization.Hooks.useLocalization

local byUnit = {
	minutes = "Feature.Moments.Label.CommentTimestampMinutes",
	hours = "Feature.Moments.Label.CommentTimestampHours",
	days = "Feature.Moments.Label.CommentTimestampDays",
	weeks = "Feature.Moments.Label.CommentTimestampWeeks",
	months = "Feature.Moments.Label.CommentTimestampMonths",
	years = "Feature.Moments.Label.CommentTimestampYears",
}

local function useCommentTimestamp(p: string)
	local timestamp = React.useMemo(function()
		return commentTimestamp.parseTimestamp(p)
	end, { p })
	local state, setState = React.useState(function()
		return DateTime.now().UnixTimestampMillis
	end)

	React.useEffect(function()
		setState(DateTime.now().UnixTimestampMillis)
		if timestamp == nil then
			return
		end

		local flag = false
		local thread

		local function scheduleUpdate()
			local unixTimestampMillis = DateTime.now().UnixTimestampMillis
			local nextChangeTimestamp = commentTimestamp.getNextChangeTimestamp(timestamp, unixTimestampMillis)
			if nextChangeTimestamp == nil then
				thread = nil
				return
			end
			local duration = math.max(0, nextChangeTimestamp - unixTimestampMillis) / 1000
			thread = task.delay(duration, function()
				thread = nil
				if flag then
					return
				end
				setState(DateTime.now().UnixTimestampMillis)
				scheduleUpdate()
			end)
		end

		scheduleUpdate()
		return function()
			flag = true
			if thread ~= nil then
				task.cancel(thread)
				thread = nil
			end
		end
	end, { timestamp })

	local relativeAge = commentTimestamp.getRelativeAge(timestamp, state)
	local localization = useLocalization({
		timestamp = if relativeAge ~= nil
			then relativeAge.unit == "now" and "Feature.Moments.Label.CommentTimestampNow" or {
				byUnit[relativeAge.unit],
				count = relativeAge.count,
			}
			else nil,
	})
	return if relativeAge ~= nil then localization.timestamp else nil
end

return useCommentTimestamp