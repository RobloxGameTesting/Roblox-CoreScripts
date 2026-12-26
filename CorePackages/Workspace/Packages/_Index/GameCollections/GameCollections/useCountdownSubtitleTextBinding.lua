local RunService = game:GetService("RunService")
local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent
local React = require(parent.React)
local calculateCountdownTime = require(GameCollections.calculateCountdownTime)

local function validateTimeValues(countdownTime): boolean -- 1 equivalent call inferred from this helper
	if countdownTime.days < 0 then
		return false
	end
	if countdownTime.hours < 0 or countdownTime.hours > 23 then
		return false
	end
	if countdownTime.minutes < 0 or countdownTime.minutes > 59 then
		return false
	end
	return true
end

local function getUpdateFrequency(x: number): number -- 2 equivalent calls inferred from this helper
	if x < 15 then
		return 1
	end
	return 15
end

local function useCountdownSubtitleTextBinding(p: number?, text: string?, kind: string?)
	local state, setState = React.useState("")
	local callback = React.useCallback(function()
		if kind ~= nil and kind ~= "" and p ~= nil and text ~= nil and text ~= "" then
			local currentKind = kind
			local now = DateTime.now()
			local difference = p - now.UnixTimestamp
			local countdownTime = calculateCountdownTime(difference)
			if validateTimeValues(countdownTime) then -- inferred equivalent call
				if countdownTime.days > 0 then
					currentKind = kind
				else
					currentKind = text:gsub("{hours}", tostring(countdownTime.hours))
						:gsub("{minutes}", tostring(countdownTime.minutes))
				end
			end
			setState(currentKind)
			return difference
		end
		return 0
	end, { kind, p, text })

	React.useEffect(function()
		callback()
	end, { callback })

	React.useEffect(function()
		local heartbeatConnection

		if kind ~= nil and kind ~= "" and p ~= nil and text ~= nil and text ~= "" then
			local now = DateTime.now()
			local v = p - now.UnixTimestamp

			if v > 0 then
				local lastTime = 0
				local updateFrequency = getUpdateFrequency(v) -- inferred equivalent call
				heartbeatConnection = RunService.Heartbeat:Connect(function()
					local now = os.clock()
					if now - lastTime < updateFrequency then
						return
					end
					lastTime = now
					v = callback()
					updateFrequency = getUpdateFrequency(v) -- inferred equivalent call
					if v <= 0 and heartbeatConnection then
						heartbeatConnection:Disconnect()
						heartbeatConnection = nil
					end
				end)
			end
		end
		return function()
			if heartbeatConnection ~= nil then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end
		end
	end, { p, callback })

	return state
end

return useCountdownSubtitleTextBinding