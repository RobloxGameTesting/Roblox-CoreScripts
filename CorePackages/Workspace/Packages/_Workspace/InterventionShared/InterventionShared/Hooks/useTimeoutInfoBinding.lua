local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

local RunService = game:GetService("RunService")

local React = require(parent.React)
local useBinding = React.useBinding
local useEffect = React.useEffect

local determineChatTimeoutInfo = require(InterventionShared.Utils.determineChatTimeoutInfo)

local function useTimeoutInfoBinding(kind: string?, seconds: number?)
	local heading, setHeading = useBinding("")
	local description, setDescription = useBinding("")

	local dateTime = if kind and kind ~= "" then DateTime.fromIsoDate(kind) else nil

	useEffect(function()
		local _, v, v2 = determineChatTimeoutInfo(dateTime, seconds)
		setHeading(v)
		setDescription(v2)
	end, { dateTime, seconds })

	useEffect(function()
		local heartbeatConnection

		if dateTime == nil then
			return
		end

		local now = DateTime.now()
		local unixTimestampDifference = dateTime.UnixTimestamp - now.UnixTimestamp

		if unixTimestampDifference <= 0 then
			return
		end

		local lastTime = 0

		heartbeatConnection = RunService.Heartbeat:Connect(function()
			local now = os.clock()

			if now - lastTime < 1 then
				return
			end

			lastTime = now

			local chatTimeoutInfo, v, v2 = determineChatTimeoutInfo(dateTime, seconds)
			setHeading(v)
			setDescription(v2)

			if chatTimeoutInfo <= 0 and heartbeatConnection then
				heartbeatConnection:Disconnect()
			end
		end)

		return function()
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
			end
		end
	end, { dateTime })

	return {
		heading = heading,
		description = description,
	}
end

return useTimeoutInfoBinding