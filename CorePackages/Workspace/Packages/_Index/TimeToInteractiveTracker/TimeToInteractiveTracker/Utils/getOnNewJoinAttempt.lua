return function()
	local success, result = pcall(function()
		return game:GetService("ExperienceService").OnNewJoinAttempt
	end)
	return if success then result else nil
end