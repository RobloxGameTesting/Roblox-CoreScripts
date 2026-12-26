local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local RunService = game:GetService("RunService")

local React = require(parent.React)

local function formatRemaining(timeLeft: number): string
	local roundedTimeLeft = math.max(math.floor(timeLeft), 0)
	local days = math.floor(roundedTimeLeft / 86400)
	local hours = math.floor(roundedTimeLeft % 86400 / 3600)
	local minutes = math.floor(roundedTimeLeft % 3600 / 60)
	local remainder = roundedTimeLeft % 60

	local texts = {}
	if days > 0 then
		table.insert(texts, string.format("%dd", days))
	end
	if hours > 0 then
		table.insert(texts, string.format("%dh", hours))
	end
	if minutes > 0 then
		table.insert(texts, string.format("%dm", minutes))
	end
	table.insert(texts, string.format("%ds", remainder))
	return table.concat(texts, " ")
end

local function computeText(p: number?)
	if p == nil then
		return ""
	end
	local timeLeft = p - DateTime.now().UnixTimestamp

	if timeLeft <= 0 then
		return ""
	end
	return formatRemaining(timeLeft)
end

local function useCountdownText(p: number?)
	local state, setState = React.useState(function()
		return computeText(p)
	end)

	React.useEffect(function()
		setState(computeText(p))

		if p == nil or p - DateTime.now().UnixTimestamp <= 0 then
			return
		end

		local heartbeatConnection
		local lastTime = 0
		heartbeatConnection = RunService.Heartbeat:Connect(function()
			local now = os.clock()
			if now - lastTime < 1 then
				return
			end
			lastTime = now
			setState(computeText(p))
			if p - DateTime.now().UnixTimestamp <= 0 and heartbeatConnection then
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
	end, { p })

	return state
end

return useCountdownText