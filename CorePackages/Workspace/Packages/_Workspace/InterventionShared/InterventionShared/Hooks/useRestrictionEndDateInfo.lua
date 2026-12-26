local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

local LocalizationService = game:GetService("LocalizationService")
local RunService = game:GetService("RunService")

local React = require(parent.React)
local useEffect = React.useEffect
local useMemo = React.useMemo
local useState = React.useState

local dependencyArray = require(parent.RoactUtils).Hooks.dependencyArray

local Localization = require(parent.RobloxAppLocales).Localization
local localization = Localization.new(LocalizationService.RobloxLocaleId)

local function formatCountdown(x: number)
	if x <= 0 then
		return nil
	end

	local rounded = math.ceil(x / 60)
	local seconds = rounded * 60

	if seconds >= 86400 then
		local number = math.ceil(seconds / 86400)

		if number == 1 then
			return (localization:Format("Feature.InExperienceIntervention.Label.TimeLeft.Day.Singular"))
		end
		return (localization:Format("Feature.InExperienceIntervention.Label.TimeLeft.Day.Plural", { number = number }))
	end

	local time = DateTime.fromUnixTimestamp(seconds)
		:FormatUniversalTime("HH:mm", LocalizationService.RobloxLocaleId)

	return localization:Format("Feature.InExperienceIntervention.Label.TimeLeft.Hours", { time = time })
end

local function useRestrictionEndDateInfo(kind: string?)
	local dateTime = if kind and kind ~= "" then DateTime.fromIsoDate(kind) else nil

	local formattedEndDate = useMemo(function()
		return if dateTime then dateTime:FormatLocalTime("LLL", LocalizationService.RobloxLocaleId) else nil
	end, dependencyArray(dateTime))

	local countdownText, setCountdownText = useState(function()
		if dateTime == nil then
			return nil
		end

		local timeLeft = math.max(dateTime.UnixTimestamp - DateTime.now().UnixTimestamp, 0)
		return formatCountdown(timeLeft)
	end)

	useEffect(function()
		if dateTime == nil then
			setCountdownText(nil)
			return
		end

		local now = DateTime.now()
		local unixTimestampDifference = dateTime.UnixTimestamp - now.UnixTimestamp

		if unixTimestampDifference <= 0 then
			setCountdownText(nil)
			return
		end

		setCountdownText(formatCountdown(unixTimestampDifference))

		local lastTime = 0
		local heartbeatConnection

		heartbeatConnection = RunService.Heartbeat:Connect(function()
			local now = os.clock()

			if now - lastTime < 1 then
				return
			end

			lastTime = now

			local timeLeft = math.max(dateTime.UnixTimestamp - DateTime.now().UnixTimestamp, 0)
			setCountdownText(formatCountdown(timeLeft))

			if timeLeft <= 0 and heartbeatConnection then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end
		end)

		return function()
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end
		end
	end, dependencyArray(dateTime, setCountdownText))

	return {
		formattedEndDate = formattedEndDate,
		countdownText = countdownText,
	}
end

return useRestrictionEndDateInfo