local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Players = game:GetService("Players")

local React = require(parent.React)

local useEffect = React.useEffect

local Constants = require(MomentsCreation.Constants)

local LocalPlayer = Players.LocalPlayer

local SegmentSelectorWidth = Constants.AudioWaveform.SegmentSelectorWidth
local WaveformWidth = Constants.AudioWaveform.WaveformWidth
local WaveformPadding = Constants.AudioWaveform.WaveformPadding

local function assetIdAsContent(p: number): string -- 1 equivalent call inferred from this helper
	return `rbxassetid://{p}`
end

local function normalizeWaveform(items)
	local maxValue = 0

	local result = {}
	for _, item in items do
		local clamped = math.max(0, item)
		table.insert(result, clamped)
		maxValue = math.max(maxValue, clamped)
	end

	if maxValue == 0 then
		return result
	end

	local result2 = {}
	for _, v in result do
		table.insert(result2, v / maxValue)
	end
	return result2
end

local function useAudioWaveform(p: number, p2: number)
	local state, setState = React.useState({})

	useEffect(function()
		setState({})

		if p2 <= 0 then
			return nil
		end

		local ratio = SegmentSelectorWidth / (WaveformWidth + WaveformPadding) / p2

		local audioWaveform = Instance.new("Folder")
		audioWaveform.Name = "AudioWaveform"

		local audioPlayer = Instance.new("AudioPlayer")
		audioPlayer.Asset = assetIdAsContent(p) -- inferred equivalent call
		audioPlayer.Parent = audioWaveform
		audioWaveform.Parent = LocalPlayer:WaitForChild("PlayerGui")

		local flag = false

		local function generate() -- 1 equivalent call inferred from this helper
			if flag or not audioPlayer.IsReady then
				return
			end
			task.spawn(function()
				local success, result = pcall(function()
					return audioPlayer:GetWaveformAsync(
						NumberRange.new(0, audioPlayer.TimeLength),
						ratio * audioPlayer.TimeLength
					)
				end)
				if not flag and success then
					setState(normalizeWaveform(result))
				end
			end)
		end

		local isReadyChangedConnection = audioPlayer:GetPropertyChangedSignal("IsReady"):Connect(generate)

		if audioPlayer.IsReady then
			generate() -- inferred equivalent call
		end

		return function()
			flag = true
			isReadyChangedConnection:Disconnect()
			audioWaveform:Destroy()
		end
	end, { p, p2 })

	return state
end

return useAudioWaveform