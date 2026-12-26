local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")

local parent = script.Parent.Parent
local React = require(parent.React)

local format = require(script.Parent.format)
local gameplay = require(script.Parent.gameplay)
local isToggleChord = require(script.Parent.isToggleChord)

local items = { "RRakRecvToAppPop", "RAppPopToDeserialize", "RDeserializeToPBQ", "RQToS", "RBscQ" }
local items2 = { "LQToS", "LBcsQ", "LRakRecvToAppPop", "LAppPopToSerialize", "LDeserializeToProcess" }

local function stageValue(instance, childName: string) -- 9 equivalent calls inferred from this helper
	local child = instance:FindFirstChild(childName)
	if not child then
		return nil
	end
	local success, result = pcall(function()
		return child:GetValue()
	end)
	return if success and typeof(result) == "number" then result else nil
end

local function sumStages(result, items, p: number)
	local sum = 0
	for _, item in items do
		local stageValue2 = stageValue(result, item) -- inferred equivalent call
		if stageValue2 and stageValue2 >= 0 and stageValue2 <= p then
			sum += stageValue2
		end
	end
	return sum
end

local function readSplit(stats)
	local success, result = pcall(function()
		return stats.Network.ServerStatsItem.DataPingDetails
	end)
	if not success or not result then
		return nil, nil, nil, nil
	end
	local measuredTotal = stageValue(result, "MeasuredTotal") -- inferred equivalent call
	if not measuredTotal or measuredTotal <= 0 then
		return nil, nil, nil, nil
	end

	return
		measuredTotal,
		sumStages(result, items, measuredTotal),
		sumStages(result, items2, measuredTotal),
		stageValue(result, "RakPing") -- inferred equivalent call
end

local function readPings(stats)
	local success, result = pcall(function()
		return stats.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	local lastMs, serverMs, clientMs, v = readSplit(stats)

	local success2, result2 = pcall(function()
		return Players.LocalPlayer:GetNetworkPing()
	end)
	local serverStatsItem = stats.Network:FindFirstChild("ServerStatsItem")

	local stats2 = if serverStatsItem then serverStatsItem:FindFirstChild("Stats") else nil
	local v2 = if stats2 then stageValue(stats2, "isLimitedByCongestionControl") else nil -- inferred equivalent call
	local v3 = if stats2 then stageValue(stats2, "packetlossLastSecond") else nil -- inferred equivalent call
	local v4 = if stats2 then stageValue(stats2, "messagesInResendQueue") else nil -- inferred equivalent call
	local peerStatsPlausible = gameplay.peerStatsPlausible(v3, v4)
	return {
		dataMs = if success and typeof(result) == "number" then result else nil,
		rakMs = if success2 and typeof(result2) == "number" and result2 >= 0 then result2 * 1000 else nil,
		lastMs = lastMs,
		serverMs = serverMs,
		clientMs = clientMs,
		splitRakMs = if peerStatsPlausible then v else nil,
		loss = if peerStatsPlausible then v3 else nil,
		resendMsgs = if peerStatsPlausible then v4 else nil,
		resendBytes = if stats2 and peerStatsPlausible then stageValue(stats2, "bytesInResendQueue") else nil, -- inferred equivalent call
		sendKbps = if serverStatsItem then stageValue(serverStatsItem, "Send kBps") else nil, -- inferred equivalent call
		receiveKbps = if serverStatsItem then stageValue(serverStatsItem, "Receive kBps") else nil, -- inferred equivalent call
		congested = if v2 and peerStatsPlausible then v2 ~= 0 else nil,
		peerStatsInvalid = not peerStatsPlausible,
	}
end

local function readAuthorityMode() -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return workspace.AuthorityMode
	end)
	return if success and typeof(result) == "EnumItem" then result.Name else nil
end

local function GameplayPopLatencyOverlay(props)
	local experienceService = props.experienceService

	local authorizeToggle = props.authorizeToggle
	local authorizationVersion = props.authorizationVersion

	local userInputService = props.userInputService or UserInputService
	local stats = props.stats or Stats
	local runService = props.runService or RunService
	local state, setState = React.useState(false)
	local text, setText = React.useState("")

	React.useEffect(function()
		local inputBeganConnection = userInputService.InputBegan:Connect(function(input)
			if not isToggleChord(input, userInputService) or userInputService:GetFocusedTextBox() ~= nil then
				return
			end
			local function toggle() -- 2 equivalent calls inferred from this helper
				setState(function(flag)
					return not flag
				end)
			end
			if authorizeToggle then
				task.spawn(function()
					if authorizeToggle() then
						toggle() -- inferred equivalent call
					end
				end)
			else
				toggle() -- inferred equivalent call
			end
		end)
		return function()
			inputBeganConnection:Disconnect()
		end
	end, { authorizeToggle, userInputService })

	React.useEffect(function()
		setState(false)
	end, { authorizationVersion })

	React.useEffect(function()
		if not state then
			return
		end
		local running = true

		local count = 0
		local maxDt = 0
		local heartbeatConnection = runService.Heartbeat:Connect(function(dt)
			count += 1
			maxDt = math.max(maxDt, dt)
		end)

		local lastSampleEpochMsByPopCode = {}
		local list = {}
		local lastTime = os.clock() - 1
		task.spawn(function()
			local function poll()
				local now = os.clock()
				local pings = readPings(stats)
				local success, result = pcall(function()
					return experienceService:GetConnectedServerInfo()
				end)
				local success2, result2 = pcall(function()
					return experienceService:GetConnectedServerProbeSnapshot()
				end)

				local result3 = if success then result else nil
				if result3 and result3.popCode then
					pcall(function()
						experienceService:SetConnectedServerProbingActive(true)
					end)
				end
				local result4 = if success2 and result2 then result2 else {}
				local currentRegion = gameplay.currentRegion(result3)
				local recentProbe = if currentRegion then gameplay.recentProbe(result4, currentRegion, 5) else nil
				pings.probeLoss = if recentProbe then recentProbe.loss else nil
				pings.probeSilentPops = if recentProbe then recentProbe.silentPops else nil
				pings.probeDown = if recentProbe then recentProbe.allSilent else nil
				local probeTargets = {}
				for _, v in result4 do
					local popCode = v.popCode
					if
						currentRegion
						and typeof(popCode) == "string"
						and string.upper(string.sub(popCode, 1, 3)) == currentRegion
					then
						table.insert(probeTargets, popCode)
						local lastSampleEpochMs = v.lastSampleEpochMs
						local lastSampleEpochM = lastSampleEpochMsByPopCode[popCode]
						if
							typeof(lastSampleEpochMs) == "number"
							and lastSampleEpochMs > 0
							and lastSampleEpochMs ~= lastSampleEpochM
						then
							if lastSampleEpochM and lastSampleEpochMs > lastSampleEpochM then
								table.insert(list, lastSampleEpochMs - lastSampleEpochM)
								if #list > 20 then
									table.remove(list, 1)
								end
							end
							lastSampleEpochMsByPopCode[popCode] = lastSampleEpochMs
						end
					end
				end
				pings.probeIntervalMs = format.historyMedian(list)
				pings.probeTargets = probeTargets

				local elapsed = now - lastTime
				if running and elapsed >= 1 then
					pings.fps = if count > 0 then count / elapsed else nil
					pings.worstFrameMs = if count > 0 then maxDt * 1000 else nil
					count = 0
					maxDt = 0
					lastTime = now
					setText(gameplay.render(result3, result4, pings, readAuthorityMode())) -- inferred equivalent call
				end
			end

			local flag = false
			while running do
				local success, result = pcall(poll)
				if not success and not flag then
					flag = true
					warn("[GameplayPopOverlay] poll failed: " .. tostring(result))
				end
				task.wait(0.2)
			end
		end)
		return function()
			running = false
			heartbeatConnection:Disconnect()
			pcall(function()
				experienceService:SetConnectedServerProbingActive(false)
			end)
		end
	end, { state })

	if not state then
		return nil
	end

	return React.createElement("Frame", {
		Name = "GameplayPopOverlay",
		AnchorPoint = Vector2.new(1, 0),

		Position = UDim2.new(1, -12, 0, 64),
		Size = UDim2.fromOffset(460, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = format.COLOR_BG,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
	}, {
		Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		Stroke = React.createElement("UIStroke", { Color = format.COLOR_BORDER, Thickness = 1 }),
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
		Panel = React.createElement("TextLabel", {
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Font = Enum.Font.Code,
			TextSize = format.TEXT_SIZE,
			TextColor3 = format.COLOR_HEADER,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			RichText = true,
			TextWrapped = true,
			Text = text,
		}),
	})
end

return GameplayPopLatencyOverlay